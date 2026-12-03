extends RefCounted

static func make(n:Node3D,p:Vector3,with_laurel:bool)->Node3D:
	var art:=preload("res://workshop.gd").new()
	var basket:=art.group(n,p)
	var weave:=art.cyl(basket,Vector3.UP*.2,.35,.47,.41,"#a67948")
	var wicker:=ShaderMaterial.new()
	wicker.shader=preload("res://lodge_wicker.gdshader")
	weave.material_override=wicker
	var bread=preload("res://inn_breakfast_loaf.gd")
	var rolls:=[Vector3(-.02,.345,-.200),Vector3(.035,.366,.01),Vector3(-.044,.382,.185)]
	for i in rolls.size():
		var loaf:=MeshInstance3D.new()
		loaf.mesh=bread.bread_mesh(bread.Portion.WHOLE)
		basket.add_child(loaf)
		loaf.position=rolls[i]
		loaf.rotation=Vector3([.07,-.16,.12][i],[-.31,.09,.38][i],[.03,-.045,.015][i])
		if i==2:loaf.name="SharingLoaf"
	art.ring(basket,Vector3.UP*.397,.467,.026,"#b48656")
	var liner:=SurfaceTool.new()
	liner.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 32:
		for j in 5:
			for corner:Vector2i in [Vector2i(0,0),Vector2i(0,1),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(1,0)]:
				var u:float=(i+corner.x)/32.
				var angle:float=lerpf(-.68,1.07,u)
				var h:float=(j+corner.y)/5.
				var fold:=.012*sin(u*TAU*4.+h*1.26)
				var radius:=lerpf(.27,.49,smoothstep(0.,.58,h))+.012*sin(h*PI)+fold
				var height:=.351+.088*sin(h*PI)-smoothstep(.54,1.,h)*(.122+.053*sin(u*PI)) + fold*.45
				liner.set_uv(Vector2(u,h))
				liner.add_vertex(Vector3(radius*cos(angle),height,radius*sin(angle)))
	liner.generate_normals()
	var napkin:=MeshInstance3D.new()
	napkin.mesh=liner.commit()
	var linen:=ShaderMaterial.new()
	linen.shader=preload("res://inn_basket_linen.gdshader")
	napkin.material_override=linen
	basket.add_child(napkin)
	var sprig:=make_laurel(art,basket)
	sprig.visible=with_laurel
	return basket

static func make_laurel(art,basket:Node3D)->Node3D:
	var sprig:=Node3D.new()
	sprig.name="LaurelSprig"
	basket.add_child(sprig)
	sprig.position=Vector3(-.31,.448,-.15)
	sprig.rotation.y=-.34
	var start:=Vector3.ZERO
	var stem:=Vector3(.32,.22,.08)
	art.beam(sprig,start,stem,.011,"#796445")
	var leaves:=SurfaceTool.new()
	leaves.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 7:
		var t:=.22+.105*i
		var side:=1. if i%2 else -1.
		var foot:=stem*t
		var point:=foot+Vector3(.15+.04*sin(i),.047+.021*i,side*(.13+.023*cos(i)))
		var rib:=foot.lerp(point,.52)+Vector3.UP*.022
		var span:=(point-foot).cross(Vector3.UP).normalized()*.049
		var tip:=foot.lerp(point,.47)
		for leaf_side:float in [-1.,1.]:
			var flank:=tip+span*leaf_side
			var tint:=Color("#789052") if leaf_side>0. else Color("#587b4a")
			for vertex:Vector3 in [foot,flank,rib,flank,point,rib]:
				leaves.set_color(tint)
				leaves.add_vertex(vertex)
	leaves.generate_normals()
	var finish:=StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo=true
	finish.vertex_color_is_srgb=true
	finish.cull_mode=BaseMaterial3D.CULL_DISABLED
	finish.roughness=.64
	leaves.set_material(finish)
	var branch:=MeshInstance3D.new()
	branch.mesh=leaves.commit()
	sprig.add_child(branch)
	return sprig

