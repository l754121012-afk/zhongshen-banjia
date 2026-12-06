extends RefCounted

# Hand-dressed treads stay level; the outer course follows the battered quarry face.
static func build(parent:Node3D,art)->void:
	var footing:Node3D=art.group(parent,Vector3(-1.7,0,-.2))
	art.box(footing,Vector3.UP*1.04,Vector3(3.01,2.07,3.91),"#776c58")
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rng:=RandomNumberGenerator.new()
	rng.seed=37491
	var heights:=[.0,.51,1.11,1.67,2.13,2.30]
	for row in 5:
		var y0:float=heights[row]
		var y1:float=heights[row+1]
		var cap:=row==4
		var half_x:=1.67 if cap else 1.57+(3.-row)*.024
		var half_z:=2.115 if cap else 2.02+(3.-row)*.024
		for side:float in [-1.,1.]:
			var steps:=3 if row%2==0 else 4
			var x0:=-half_x
			for i in steps:
				var x1:float=half_x if i==steps-1 else lerpf(-half_x,half_x,(i+1.)/steps)+rng.randf_range(-.20,.20)
				var d:float=half_z if cap else .34+rng.randf_range(-.04,.055)
				if side<0. and cap:break
				var z:float=0. if cap else side*(half_z-d*.5+rng.randf_range(-.014,.016))
				block(surface,Vector3((x0+x1)*.5,(y0+y1)*.5,z),Vector3(x1-x0-.013,y1-y0-.013,2.*d if cap else d),rng.randf_range(.84,1.),rng)
				x0=x1
			if cap:continue
			var z0:float=-half_z+.34
			var side_steps:=4 if row%2==0 else 3
			for i in side_steps:
				var z1:float=half_z-.34 if i==side_steps-1 else lerpf(-half_z+.34,half_z-.34,(i+1.)/side_steps)+rng.randf_range(-.16,.16)
				block(surface,Vector3(side*(half_x-.15),(y0+y1)*.5,(z0+z1)*.5),Vector3(.30,y1-y0-.013,z1-z0-.015),rng.randf_range(.82,.99),rng)
				z0=z1
	var wall:=MeshInstance3D.new()
	wall.mesh=surface.commit()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://foundry_dressed_stone.gdshader")
	mat.set_shader_parameter("aggregate",preload("res://art/lodge_gravel.jpg"))
	wall.material_override=mat
	footing.add_child(wall)

static func block(st:SurfaceTool,center:Vector3,size:Vector3,value:float,rng:RandomNumberGenerator)->void:
	var half:=size*.5
	var pts:Array[Vector3]=[]
	for level in 4:
		var bevel:=.045 if level==0 or level==3 else .0
		var y:float=[-half.y,-half.y+.036,half.y-.048,half.y][level]
		for corner:Vector2 in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
			pts.append(Vector3(corner.x*(half.x-bevel),y+rng.randf_range(-.008,.008),corner.y*(half.z-bevel))+center)
	for level in 3:
		for i in 4:
			var j:=(i+1)%4
			face(st,pts[level*4+i],pts[level*4+j],pts[level*4+4+j],pts[level*4+4+i],value)
	face(st,pts[12],pts[13],pts[14],pts[15],value)

static func face(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,value:float)->void:
	var normal:=(c-a).cross(b-a).normalized()
	for pt:Vector3 in [a,b,c,a,c,d]:
		st.set_color(Color(value,value,value))
		st.set_normal(normal)
		st.add_vertex(pt)
