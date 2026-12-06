extends RefCounted

# Twelve timber felloes bolted between the front and rear paddle rails.
# Both rims share one mesh and one draw surface.
static func rails(wheel:Node3D,timber:Material) -> void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side:float in [-1.,1.]:
		for plank in 12:
			for segment in 4:
				var a:=TAU*(plank+segment/4.)/12.+.005
				var b:=TAU*(plank+(segment+1.)/4.)/12.-.005 if segment==3 else TAU*(plank+(segment+1.)/4.)/12.+.005
				var z:=side*.235
				var section:=[Vector2(1.73,z-.055),Vector2(1.86,z-.055),Vector2(1.91,z-.025),Vector2(1.91,z+.025),Vector2(1.86,z+.055),Vector2(1.73,z+.055)]
				for edge in section.size():
					var v:Vector2=section[edge]
					var w:Vector2=section[(edge+1)%section.size()]
					for c:Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
						var theta:=lerpf(a,b,c.x)
						var dims:=v.lerp(w,c.y)
						var normal:=Vector2(w.y-v.y,v.x-w.x).normalized()
						st.set_normal(Vector3(cos(theta)*normal.x,sin(theta)*normal.x,normal.y))
						st.set_uv(Vector2((segment+c.x)/4.,fmod(plank*.27+.14*c.y,1.)))
						st.add_vertex(Vector3(cos(theta)*dims.x,sin(theta)*dims.x,dims.y))
	st.set_material(timber)
	var rim:=MeshInstance3D.new()
	rim.mesh=st.commit()
	wheel.add_child(rim)
