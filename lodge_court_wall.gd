extends RefCounted

# Continuous lime walls and segmented coping share the store's existing footprint.
static func finish(wall:MeshInstance3D,base:Vector3,size:Vector2,height:float)->void:
	var render:=ShaderMaterial.new()
	render.shader=preload("res://lodge_court_plaster.gdshader")
	render.set_shader_parameter("stone",preload("res://art/lodge_gravel.jpg"))
	render.set_shader_parameter("floor_y",base.y)
	wall.material_override=render
	var coping:=SurfaceTool.new()
	coping.begin(Mesh.PRIMITIVE_TRIANGLES)
	var along:=Vector3.RIGHT if size.x>size.y else Vector3.BACK
	var across:=Vector3(-along.z,0,along.x)
	var length:=maxf(size.x,size.y)+.09
	var width:=minf(size.x,size.y)+.14
	var count:=maxi(2,roundi(length/.89))
	var profile:=[Vector2(-.50,-.045),Vector2(-.52,.052),Vector2(-.39,.123),Vector2(.36,.135),Vector2(.52,.056),Vector2(.50,-.045)]
	var tints:=[Color("#a58264"),Color("#b29472"),Color("#af886c"),Color("#b59b78")]
	for i in count:
		var start:=((float(i)/count)-.50)*length+.009
		var end:=((float(i+1)/count)-.50)*length-.009
		var tint:Color=tints[(i*7+roundi(base.x))%tints.size()]
		var tilt:=.014*sin(i*2.27)
		var left:=PackedVector3Array()
		var right:=PackedVector3Array()
		for q:Vector2 in profile:
			var section:=across*q.x*width+Vector3.UP*(height+q.y+tilt*q.x)
			left.append(section+along*start)
			right.append(section+along*end)
		for j in profile.size():
			var k:=(j+1)%profile.size()
			facet(coping,left[j],right[j],right[k],tint)
			facet(coping,left[j],right[k],left[k],tint)
		for j in range(1,profile.size()-1):
			facet(coping,left[0],left[j],left[j+1],tint.darkened(.09))
			facet(coping,right[0],right[j+1],right[j],tint.darkened(.09))
	var stone:=StandardMaterial3D.new()
	stone.vertex_color_use_as_albedo=true
	stone.vertex_color_is_srgb=true
	stone.cull_mode=BaseMaterial3D.CULL_DISABLED
	stone.roughness=.92
	coping.set_material(stone)
	var cap:=MeshInstance3D.new()
	cap.mesh=coping.commit()
	wall.get_parent().add_child(cap)
	cap.position=base

static func facet(surface:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,tint:Color)->void:
	var normal:=(b-a).cross(c-a).normalized()
	surface.set_normal(normal)
	surface.set_color(tint)
	for v:Vector3 in [a,c,b]:surface.add_vertex(v)
