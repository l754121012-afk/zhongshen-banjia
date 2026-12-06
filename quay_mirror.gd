extends Node3D

# A shallow, hammered bronze dish. Its lip, hinge and changing reflection stay
# legible from the helm as well as during the installation close-up.
var face:=ShaderMaterial.new()
var swivel:=Node3D.new()
var aimed:=Basis.IDENTITY
var waterline:=Vector2.ZERO
var rock_edge:=Vector3.ZERO
var cast_amount:=1.

func build(target:Vector3,radius:float)->void:
	add_child(swivel)
	rock_edge=Vector3(target.x,target.z,radius)
	swivel.look_at(target,Vector3.UP,true)
	aimed=swivel.basis
	var art:=preload("res://workshop.gd").new()
	var back:=art.cyl(swivel,Vector3(0,0,-.09),.46,.39,.13,"#685541",32)
	back.rotation.x=PI*.5
	var dish:=SurfaceTool.new()
	dish.begin(Mesh.PRIMITIVE_TRIANGLES)
	for band in 4:
		for j in 36:
			var a:=point(band,j)
			var b:=point(band+1,j)
			var c:=point(band+1,j+1)
			var d:=point(band,j+1)
			for v:Vector3 in [a,b,c,a,c,d]:
				dish.set_normal(Vector3(-v.x*.87,-v.y*.87,1.).normalized())
				dish.add_vertex(v)
	var bowl:=MeshInstance3D.new()
	bowl.mesh=dish.commit()
	face.shader=preload("res://quay_mirror.gdshader")
	bowl.material_override=face
	swivel.add_child(bowl)
	var edge:=art.ring(swivel,Vector3(0,0,.105),.485,.033,"#cba56b")
	edge.rotation.x=PI*.5
	for side:float in [-1.,1.]:
		art.beam(self,Vector3(side*.24,-.48,0),Vector3(side*.51,0,0),.044,"#a78758")
		art.ball(self,Vector3(side*.50,0,0),Vector3.ONE*.12,"#d8a65b")
	waterline=Vector2(global_position.x,global_position.z)

func point(ring:int,index:int)->Vector3:
	var radius:=.472*ring/4.
	var bearing:=TAU*index/36.
	return Vector3(cos(bearing)*radius,sin(bearing)*radius,-.018+.50*radius*radius)

func aim(age:float)->void:
	var u:=smoothstep(.22,1.36,age) if age>=0. else 1.
	swivel.basis=aimed*Basis(Vector3.RIGHT,(1.-u)*-.84)
	cast_amount=smoothstep(.77,1.72,age) if age>=0. else 1.
	face.set_shader_parameter("throw_light",cast_amount)

func illuminate(water:ShaderMaterial)->void:
	water.set_shader_parameter("mirror_source",waterline)
	water.set_shader_parameter("mirror_rock",rock_edge)
	water.set_shader_parameter("mirror_cast",cast_amount)
