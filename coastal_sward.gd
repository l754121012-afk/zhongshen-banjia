extends RefCounted

# One wind-bent coastal grass asset, rendered in short strips so unseen
# bends can be culled. Nodes which conduct the bell wave supply their own material.
static var clump:Mesh
static var calm:ShaderMaterial

static func grass_mesh()->Mesh:
	if clump:return clump
	var tufts:=SurfaceTool.new();tufts.begin(Mesh.PRIMITIVE_TRIANGLES)
	for stem in 13:
		var az:=stem*2.39996
		var base:=Vector3(cos(az)*.45,0.,sin(az)*.60)
		var spread:=Vector3(cos(az)*.54,0.,sin(az)*.61)
		var width:=Vector3(-sin(az),0.,cos(az))*.050
		var height:=.62+.42*absf(sin(az*2.3))
		for row in 5:
			for corner:Vector2 in [Vector2(0,0),Vector2(1,1),Vector2(1,0),Vector2(0,0),Vector2(0,1),Vector2(1,1)]:
				var u:float=(row+corner.y)/5.
				var center:=base+Vector3.UP*(height*u)+spread*u*u
				var edge:float=(corner.x*2.-1.)*(.24+.76*sin(u*PI)) if u<.99 else 0.
				tufts.set_uv(Vector2(0.,u));tufts.set_normal(Vector3.UP)
				tufts.set_color(Color("#455d49").lerp(Color("#a7a67e"),u).srgb_to_linear())
				tufts.add_vertex(center+width*edge)
		if stem%3:continue
		var plume:=base+Vector3.UP*height+spread
		for corner:Vector2 in [Vector2(-1,0),Vector2(0,1),Vector2(1,0),Vector2(-1,0),Vector2(1,0),Vector2(0,-.8)]:
			tufts.set_uv(Vector2(1,1));tufts.set_color(Color("#c4b991").srgb_to_linear());tufts.set_normal(Vector3.UP)
			tufts.add_vertex(plume+width*corner.x+Vector3(.085,.134,.025)*corner.y)
	clump=tufts.commit()
	return clump

static func place(parent:Node3D,transforms:Array[Transform3D],material:ShaderMaterial)->void:
	var mesh:=grass_mesh()
	var tiles:Dictionary[int,Array]={}
	for transform in transforms:
		var index:=floori(transform.origin.x/64.)
		if not tiles.has(index):tiles[index]=[]
		tiles[index].append(transform)
	for index in tiles:
		var group:Array=tiles[index]
		var center:Vector3=group[group.size()/2].origin
		var foliage:=MultiMesh.new();foliage.transform_format=MultiMesh.TRANSFORM_3D;foliage.mesh=mesh
		foliage.instance_count=group.size()
		for i in group.size():
			var transform:Transform3D=group[i];transform.origin-=center
			foliage.set_instance_transform(i,transform)
		var patch:=MultiMeshInstance3D.new();patch.multimesh=foliage;patch.material_override=material
		patch.position=center;patch.visibility_range_end=190.;patch.visibility_range_end_margin=20.
		patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;parent.add_child(patch)

static func verge(parent:Node3D,points:PackedVector2Array,half_width:float,seed_value:int,material:ShaderMaterial=null)->void:
	if points.size()<2:return
	if not calm:
		calm=ShaderMaterial.new()
		calm.shader=preload("res://bell_shore_grass.gdshader")
	var poses:Array[Transform3D]=[]
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value
	for n in points.size()-1:
		var start:=points[n]
		var leg:=points[n+1]-start
		var length:=leg.length()
		if length<.1:continue
		var along:=leg/length
		var across:=Vector2(-along.y,along.x)
		for side:float in [-1.,1.]:
			var walked:=rng.randf_range(.2,4.6)
			while walked<length:
				var offset:=half_width+rng.randf_range(.35,2.20)
				var centre:=start+walked*along+side*offset*across
				var vigour:=rng.randf_range(.34,.77)
				for j in rng.randi_range(3,7):
					var root:=centre+along*rng.randf_range(-1.48,1.48)+across*rng.randf_range(-.27,.71)
					var scale:=vigour*rng.randf_range(.61,1.26)
					var basis:=Basis(Vector3.UP,rng.randf_range(-PI,PI)).scaled(Vector3(scale*1.12,scale,scale))
					var foot:Vector3=parent.surface(root)
					poses.append(Transform3D(basis,foot-Vector3.UP*.048))
				walked+=rng.randf_range(3.1,8.4)
	place(parent,poses,material if material else calm)
