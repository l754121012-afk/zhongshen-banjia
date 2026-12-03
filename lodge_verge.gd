extends RefCounted

const TREE_WIDE:=preload("res://art/lodge_verge/CommonTree_1.glb")
const TREE_TALL:=preload("res://art/lodge_verge/CommonTree_2.glb")
const SHRUB:=preload("res://art/lodge_verge/Bush_1.glb")
const BERRIES:=preload("res://art/lodge_verge/BushBerries_1.glb")

func build(land:Node3D)->void:
	var verge:=Node3D.new()
	verge.name="LodgeVerge"
	land.add_child(verge)
	var foliage_materials:Dictionary={}
	var entries:=[
		[TREE_TALL,19.,0.,1.79,1.55], [TREE_WIDE,27.,0.,2.06,-.42],
		[TREE_WIDE,18.,-11.5,2.08,1.03], [TREE_TALL,9.5,14.,1.88,-.63],
		[TREE_WIDE,-4.8,16.5,1.74,1.4], [TREE_TALL,9.3,17.3,1.14,-.6],
		[TREE_WIDE,16.2,15.0,1.26,2.8], [TREE_TALL,-11.0,11.8,1.24,2.2],
		[SHRUB,-2.7,13.2,.76,.9], [BERRIES,-1.5,13.4,.55,-.3],
		[SHRUB,8.3,12.7,.78,-1.5], [BERRIES,9.1,12.5,.55,2.1],
		[SHRUB,10.1,13.5,.71,.6], [SHRUB,-7.7,8.1,.55,1.3],
		[BERRIES,12.3,7.2,.52,2.6], [SHRUB,13.2,7.7,.63,.5]
	]
	for patch:Vector3 in [Vector3(-12.,-16.,1.12),Vector3(-5.,-16.9,1.25),Vector3(4.,-16.5,.97),
			Vector3(10.3,-15.8,1.24),Vector3(20.,-16.6,1.16),Vector3(31.,-15.8,1.05)]:
		entries.append([TREE_TALL if patch.x>6. else TREE_WIDE,patch.x,patch.y,patch.z,patch.x*.46])
	for x:float in [-11.,-3.,7.,13.2,22.,30.]:
		var z:float=(land.coast_edge(x)-1.)*.93
		entries.append([TREE_WIDE if x<14. else TREE_TALL,x,z,1.10+.19*sin(x),x*.73])
	for item:Array in entries:
		var scene:PackedScene=item[0]
		var plant:=scene.instantiate() as Node3D
		verge.add_child(plant)
		plant.position=land.surface(Vector2(item[1],item[2]))
		plant.scale=Vector3.ONE*float(item[3])
		plant.rotation.y=item[4]
		for part:MeshInstance3D in plant.find_children("*","MeshInstance3D",true,false):
			for surface in part.mesh.get_surface_count():
				var source:=part.mesh.surface_get_material(surface)
				var tint:="#66835b"
				if source.resource_name=="Wood":tint="#896c51"
				elif source.resource_name=="Berry":tint="#aa6959"
				elif scene==TREE_TALL:tint="#567b64"
				elif scene==SHRUB:tint="#788958"
				if source.resource_name=="Green":
					if not foliage_materials.has(tint):
						var foliage:=ShaderMaterial.new()
						foliage.shader=preload("res://lodge_crown.gdshader")
						foliage.set_shader_parameter("foliage",Color(tint))
						foliage_materials[tint]=foliage
					part.set_surface_override_material(surface,foliage_materials[tint])
					var height:=3.07 if scene==TREE_TALL else (2.44 if scene==TREE_WIDE else 1.22)
					part.set_instance_shader_parameter("plant_height",height*float(item[3]))
					if float(item[3])>1.7:
						part.set_instance_shader_parameter("open_crown",1.)
						add_leaf_sprays(part,surface,tint,roundi(float(item[1])*29.))
				else:
					part.set_surface_override_material(surface,land.art.material(tint))
	draw_shoulders(land,verge)

func draw_shoulders(land:Node3D,verge:Node3D)->void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=13942
	var grass:=SurfaceTool.new()
	grass.begin(Mesh.PRIMITIVE_TRIANGLES)
	var route:=[Vector2(29,-7.8),Vector2(24,-6.8),Vector2(18,-5),Vector2(13,-.3),Vector2(8,4.5),Vector2(5.8,6.8)]
	for j in route.size()-1:
		var start:Vector2=route[j]
		var end:Vector2=route[j+1]
		var side:=start.direction_to(end).orthogonal()
		for group in 9:
			var at:=start.lerp(end,rng.randf())+side*rng.randf_range(3.2,6.4)*(1. if group%2 else -1.)
			for clump in rng.randi_range(3,7):
				var foot:=at+Vector2(rng.randf_range(-.58,.58),rng.randf_range(-.42,.42))
				var lane:=lerpf(1.5,-8.,smoothstep(5.,24.,foot.x))+6.*smoothstep(29.,45.,foot.x)
				var drive:=lerpf(8.5,-7.4,smoothstep(2.,24.,foot.x))
				if minf(absf(foot.y-lane),absf(foot.y-drive))<3.4:continue
				if ((foot-Vector2(-4,2))*Vector2(.83,.75)).length()<8.2:continue
				draw_tuft(grass,land.surface(foot),rng)
	var ink:=StandardMaterial3D.new()
	ink.vertex_color_use_as_albedo=true;ink.vertex_color_is_srgb=true
	ink.cull_mode=BaseMaterial3D.CULL_DISABLED;ink.roughness=.91
	grass.set_material(ink);grass.generate_normals()
	var patch:=MeshInstance3D.new()
	patch.mesh=grass.commit()
	patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	verge.add_child(patch)

func draw_tuft(mesh:SurfaceTool,foot:Vector3,rng:RandomNumberGenerator)->void:
	var size:=rng.randf_range(.13,.30)
	var base:=Color("#788454").lerp(Color("#988b56"),rng.randf())
	for blade in 5:
		var angle:=rng.randf_range(-1.55,1.8)
		var out:=Vector3(cos(angle),0.,sin(angle))
		var width:=out.cross(Vector3.UP)*size*rng.randf_range(.064,.13)
		var root:=foot+out*size*.13-Vector3.UP*.026
		var bend:=root+out*size*.19+Vector3.UP*size*.43
		var tip:=bend+out*size*rng.randf_range(.23,.81)+Vector3.UP*size*rng.randf_range(.19,.71)
		mesh.set_color(base.darkened(.14))
		for p:Vector3 in [root-width,root+width,bend+width*.68,root-width,bend+width*.68,bend-width*.68]:mesh.add_vertex(p)
		mesh.set_color(base.lightened(.19))
		for p:Vector3 in [bend-width*.68,bend+width*.68,tip]:mesh.add_vertex(p)

# The imported model is Z-up and its mesh has a scale of 100. Build in
# the plant parent's upright metre space so leaf fans do not stand on edge.
func add_leaf_sprays(part:MeshInstance3D,surface:int,tint:String,variation:int)->void:
	var verts:PackedVector3Array=part.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
	var cells:Dictionary={}
	for vertex in verts:
		var p:=part.transform*vertex
		var cell:=Vector3i((p/Vector3(.42,.33,.42)).floor())
		var data:Vector4=cells.get(cell,Vector4.ZERO)
		cells[cell]=data+Vector4(p.x,p.y,p.z,1.)
	var rng:=RandomNumberGenerator.new()
	rng.seed=variation
	var leaves:=SurfaceTool.new()
	leaves.begin(Mesh.PRIMITIVE_TRIANGLES)
	for cell:Vector3i in cells:
		var sample:Vector4=cells[cell]
		var center:=Vector3(sample.x,sample.y,sample.z)/sample.w
		var shade:=Color(tint).lerp(Color("#98a269"),rng.randf_range(.12,.38))
		if rng.randf()<.22:continue
		var size:=rng.randf_range(.16,.32)
		crown_lobe(leaves,center,Vector3(size*1.13,size*.77,size),shade,rng)
		for sprig in 11:
			var az:=rng.randf()*TAU
			var radial:=Vector3(cos(az),rng.randf_range(-.33,.37),sin(az))
			var tip:=center+radial*size*.97
			draw_shoot(leaves,tip,radial,shade,rng)
	var ink:=ShaderMaterial.new()
	ink.shader=preload("res://art/lodge_verge/lodge_sprays.gdshader")
	leaves.set_material(ink)
	var sprays:=MeshInstance3D.new()
	sprays.mesh=leaves.commit()
	part.get_parent().add_child(sprays)

func crown_lobe(mesh:SurfaceTool,center:Vector3,radii:Vector3,ink:Color,rng:RandomNumberGenerator)->void:
	var rings:Array[PackedVector3Array]=[]
	var phase:=rng.randf()*TAU
	for row in 5:
		var ring:=PackedVector3Array()
		var lat:=PI*row/4.
		for j in 8:
			var angle:=phase+TAU*j/8.+.21*(row%2)
			var radial:=rng.randf_range(.90,1.12)
			ring.append(Vector3(sin(lat)*cos(angle)*radial,cos(lat),sin(lat)*sin(angle)*radial))
		rings.append(ring)
	for row in 4:
		for j in 8:
			var k:=(j+1)%8
			for direction:Vector3 in [rings[row][j],rings[row+1][j],rings[row+1][k],rings[row][j],rings[row+1][k],rings[row][k]]:
				mesh.set_color(ink.darkened(.13*(1.-direction.y)))
				mesh.set_normal((direction/radii).normalized())
				mesh.add_vertex(center+direction*radii)
func draw_shoot(leaves:SurfaceTool,tip:Vector3,radial:Vector3,shade:Color,rng:RandomNumberGenerator)->void:
	var tangent:=radial.cross(Vector3.UP).normalized()
	for side:float in [-1.,1.]:
		var dir:=(radial+side*tangent*.72).normalized()
		var width:=dir.cross(Vector3.UP)*rng.randf_range(.022,.042)
		var end:=tip+dir*rng.randf_range(.10,.18)+Vector3.DOWN*.023
		var mid:=tip.lerp(end,.46)+Vector3.UP*.012
		var ring:=[tip,mid-dir*.019+width*.82,mid+dir*.026+width,end,mid+dir*.026-width,mid-dir*.019-width*.82]
		for i in 6:
			leaves.set_color(shade.lightened(.04 if i>2 else .095))
			leaves.set_normal((Vector3.UP+radial*.48).normalized())
			for p:Vector3 in [mid+Vector3.UP*.007,ring[i],ring[(i+1)%6]]:leaves.add_vertex(p)