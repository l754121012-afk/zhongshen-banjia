extends Node3D

var jets:MeshInstance3D

func build(cistern:Node3D)->void:
	cistern.add_child(self)
	position=Vector3(0,.62,0)
	var a:=preload("res://workshop.gd").new()
	var block:=preload("res://quarry_stone.gd").blocks("#b5a58b","#847e6b")
	var stand:=a.cyl(self,Vector3.UP*.27,.32,.21,.66,"#b7a68f",12)
	stand.material_override=block
	a.cyl(self,Vector3.UP*.61,.24,.34,.18,"#66857e",16)
	a.cyl(self,Vector3.UP*.75,.34,.17,.13,"#af9668",16)
	a.ball(self,Vector3.UP*.85,Vector3(.23,.30,.23),"#79938a",true)
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 6:
		var theta:=j*TAU/6.+.24
		var dir:=Vector3(cos(theta),0,sin(theta))
		var crosswise:=dir.cross(Vector3.UP)
		var mouth:=dir*.28+Vector3.UP*.64
		var spout:=a.beam(self,mouth-dir*.10,mouth+dir*.105,.061,"#8a7960")
		var start:=mouth+dir*.11
		var reach:=1.07+.13*sin(j*3.24)
		for k in 16:
			for i in 6:
				for uv:Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
					var t:float=(k+uv.y)/16.
					var u:float=(i+uv.x)/6.
					var position_on_arc:=start+dir*(reach*t)+Vector3.UP*(.94*t-1.72*t*t)
					var tangent:=(dir*reach+Vector3.UP*(.94-3.44*t)).normalized()
					var normal:=crosswise*cos(TAU*u)+tangent.cross(crosswise)*sin(TAU*u)
					st.set_normal(normal)
					st.set_uv(Vector2(u,t))
					st.add_vertex(position_on_arc+normal*lerpf(.041,.022,t))
	var m:=ShaderMaterial.new()
	m.shader=preload("res://spring_ascent.gdshader")
	st.set_material(m)
	jets=MeshInstance3D.new();add_child(jets)
	jets.mesh=st.commit()
	jets.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	jets.hide()

func fill(age:float, mature:bool)->void:
	var length:=smoothstep(.46,1.12,age) if mature else 0.
	jets.visible=length>.01
	jets.set_instance_shader_parameter("reach",length)
