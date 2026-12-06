extends RefCounted

static var relief:ArrayMesh

static func make()->ArrayMesh:
	if relief:return relief
	var clay:=SurfaceTool.new()
	clay.begin(Mesh.PRIMITIVE_TRIANGLES)
	var base:=Color("#738979")
	var lip:=Color("#d2af72")
	var face:=Color("#b29360")
	var steps:=32
	for row in 13:
		for step in steps:
			for k:Vector2i in [Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]:
				var r:=float(row+k.y)/13.
				var a:=TAU*float(step+k.x)/steps
				var x:=sin(a)*r*(.196+.064*maxf(0.,cos(a)))
				var y:=cos(a)*r*.249
				var z:=.017+.072*(1.-r*r)
				# A broad brow, a long nasal bridge and a lip of unpolished bronze.
				z+=.025*exp(-pow((absf(x)-.067)/.052,2.)-pow((y-.07)/.037,2.))
				z+=.048*exp(-pow(x/.026,2.)-pow((y-.009)/.094,2.))
				z+=.011*exp(-pow(x/.044,2.)-pow((y+.072)/.015,2.))
				z-=.019*exp(-pow((absf(x)-.069)/.049,2.)-pow((y-.041)/.021,2.))
				var edge:=smoothstep(.80,.91,r)*(1.-smoothstep(.96,1.,r))
				var color:=face.lerp(base,smoothstep(.46,.90,r))
				clay.set_color(color.lerp(lip,edge))
				clay.add_vertex(Vector3(x,y,z+.015*edge))
	for side:float in [-1.,1.]:
		for i in 34:
			for k:Vector2i in [Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]:
				var t:=float(i+k.x)/34.
				var a:=t*TAU*1.24-.74
				var radius:=lerpf(.111,.016,t)
				var outer:=radius+(float(k.y)-.5)*.025*(1.-.70*t)
				var x:=side*(.153+cos(a)*outer*.65+.058*(1.-t))
				var y:=.057+sin(a)*outer*1.18
				clay.set_color(lip.lerp(base,t*.54+(.14 if k.y==0 else 0.)))
				clay.add_vertex(Vector3(x,y,.048+.018*t+.024*sin(PI*t)))
	clay.generate_normals()
	relief=clay.commit()
	var cast:=StandardMaterial3D.new()
	cast.vertex_color_use_as_albedo=true;cast.vertex_color_is_srgb=true
	cast.cull_mode=BaseMaterial3D.CULL_DISABLED
	cast.metallic=.48;cast.roughness=.53
	relief.surface_set_material(0,cast)
	return relief
