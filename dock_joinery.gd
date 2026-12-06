extends RefCounted

static var boards:Dictionary={}
static var oak_body:ArrayMesh

static func wood(tint:String,staves:=false)->ShaderMaterial:
	var key:=str([tint,staves])
	if not boards.has(key):
		var mat:=ShaderMaterial.new()
		mat.shader=preload("res://harbour_cargo_wood.gdshader")
		mat.set_shader_parameter("wood",preload("res://art/westwind_timber.jpg"))
		mat.set_shader_parameter("stain",Color(tint))
		mat.set_shader_parameter("round_staves",staves)
		boards[key]=mat
	return boards[key]

# Each stave follows the same five measured radii. Mesh and materials are
# shared between the harbour, camp and outlying jobs; shadows follow the belly.
static func cask()->ArrayMesh:
	if oak_body:return oak_body
	var ys:=[0.,.12,.36,.68,.97,1.19,1.30]
	var rs:=[.465,.498,.550,.571,.543,.498,.468]
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in ys.size()-1:
		for i in 18:
			for k:Vector2i in [Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(0,1)]:
				var level:=j+k.y
				var a:=TAU*(i+k.x)/18.
				var radial:=Vector3(cos(a),0.,sin(a))
				var lean:float=(rs[j]-rs[j+1])/(ys[j+1]-ys[j])
				st.set_normal((radial+Vector3.UP*lean).normalized())
				st.set_uv(Vector2((i+k.x)/18.,float(ys[level])/1.30))
				st.add_vertex(radial*float(rs[level])+Vector3.UP*float(ys[level]))
	oak_body=st.commit()
	oak_body.surface_set_material(0,wood("#a78661",true))
	return oak_body
