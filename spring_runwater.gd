extends RefCounted

static func material(kind:int,direction:=1.)->ShaderMaterial:
	var m:=ShaderMaterial.new()
	if kind==1:
		m.shader=preload("res://spring_ascent.gdshader")
		m.set_shader_parameter("falling",true)
		return m
	m.shader=preload("res://spring_runwater.gdshader")
	m.set_shader_parameter("flow_kind",kind)
	m.set_shader_parameter("direction",direction)
	return m

# Cut a continuous sheet into narrow strips so its edge can move with the current.
static func sheet(parent:Node3D,width:float,height:float,spray:float,on_wheel:bool)->MeshInstance3D:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 11:
		for i in 4:
			for corner:Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
				var u:float=(i+corner.x)/4.
				var v:float=(j+corner.y)/11.
				st.set_uv(Vector2(u,v))
				st.set_normal(Vector3.FORWARD)
				var deflect:=-.46*sin(PI*v)-.32*v if on_wheel else 0.
				st.add_vertex(Vector3(deflect+(u-.5)*width*(.76+.44*v),-height*v,-spray*sqrt(v)))
	st.set_material(material(1))
	var water:=MeshInstance3D.new()
	water.mesh=st.commit()
	water.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(water)
	return water
