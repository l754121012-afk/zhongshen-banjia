extends RefCounted

# The longer panel rides over the left shoulder, leaving the horn arm free.
static func dress(parent:Node3D)->void:
	weave(parent,false)
	weave(parent,true)
	var art:=preload("res://workshop.gd").new()
	var pin:=art.ring(parent,Vector3(-.28,1.27,-.235),.077,.018,"#cfaa66")
	pin.rotation.z=PI*.48
	art.beam(parent,Vector3(-.27,1.20,-.255),Vector3(-.29,1.34,-.225),.013,"#d4b574")

static func weave(parent:Node3D,shawl:bool)->void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	const COLS:=44
	const ROWS:=9
	for j in ROWS:
		for i in COLS:
			for k:Vector2i in [Vector2i(i,j),Vector2i(i+1,j),Vector2i(i+1,j+1),Vector2i(i,j),Vector2i(i+1,j+1),Vector2i(i,j+1)]:
				var u:float=float(k.x)/COLS
				var v:float=float(k.y)/ROWS
				var a:=u*TAU
				var pos:=panel(a,v,shawl)
				var da:=panel(a+.002,v,shawl)-panel(a-.002,v,shawl)
				var dv:=panel(a,v+.002,shawl)-panel(a,v-.002,shawl)
				st.set_normal(da.cross(dv).normalized())
				st.set_uv(Vector2(u,v))
				st.add_vertex(pos)
	var material:=ShaderMaterial.new()
	material.shader=preload("res://ferryman_cloth.gdshader")
	material.set_shader_parameter("shoulder",shawl)
	material.set_shader_parameter("dye",Color("#566e78") if shawl else Color("#314d58"))
	material.set_shader_parameter("thread",Color("#d1ac70") if shawl else Color("#b29768"))
	var garment:=MeshInstance3D.new()
	garment.mesh=st.commit()
	garment.material_override=material
	parent.add_child(garment)

static func panel(a:float,v:float,shawl:bool)->Vector3:
	var fold:=sin(9.*a+1.4*v+.4*sin(2.*a))
	if shawl:
		var drop:=.38+.24*(1.-cos(a))+.11*sin(a)
		var width:=.19+.26*sin(minf(v*1.65,1.)*PI*.5)-.085*v
		var radius:=width+.029*fold*v
		return Vector3(cos(a)*radius-.024*v,1.44-v*drop+.032*sin(3.*a)*v,sin(a)*(radius*1.07))
	var radius:=.245+.18*v+.055*sin(PI*v)+fold*(.011+.040*v)
	return Vector3(cos(a)*radius-.066*v,1.19-1.10*v+.047*v*sin(3.*a+.4),sin(a)*radius*.87)
