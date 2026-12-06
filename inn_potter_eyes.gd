extends RefCounted

var eyes:Array[ShaderMaterial]=[]

func fit(head:Node3D,older:=false)->void:
	for side:float in [-1.,1.]:
		var ink:=ShaderMaterial.new()
		ink.shader=preload("res://inn_potter_gaze.gdshader")
		eyes.append(ink)
		var surface:=SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for col in 24:
			for row in 8:
				for corner:Vector2i in [Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]:
					var u:float=(col+corner.x)/24.
					var v:float=(row+corner.y)/8.
					var x:=side*.156+(u-.5)*.164
					var opening:=.058 if older else .080
					var tilt:=-.020 if older else .017
					var y:=.299+(v-.46)*opening*pow(maxf(.0001,sin(u*PI)),.74)+side*(u-.5)*tilt
					var z:=skin_depth(x,y)+.010+sin(u*PI)*sin(v*PI)*.010
					surface.set_uv(Vector2(u,v))
					surface.set_normal(Vector3(x*2.4,(y-.25)*2.7,1.).normalized())
					surface.add_vertex(Vector3(x,y,z))
		var eye:=MeshInstance3D.new()
		eye.mesh=surface.commit();eye.material_override=ink;head.add_child(eye)
		brow(head,side,older)
		if not older:hair(head,side)

func skin_depth(x:float,y:float)->float:
	return .020+.335*sqrt(maxf(.01,1.-pow(x/.38,2.)-pow((y-.25)/.34,2.)))

func brow(head:Node3D,side:float,older:bool)->void:
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 20:
		for corner:int in [0,1,2,0,2,3]:
			var t:float=(i+(1 if corner==1 or corner==2 else 0))/20.
			var top:=corner==2 or corner==3
			var x:=side*(.073+.172*t)
			var y:=.355+.026*sin(t*PI)-.009*t+(.010+.017*sin(t*PI))*(1. if top else -.16)*(1.-.78*t)
			if older:y-=.012+.018*t-.007*sin(PI*t)
			surface.set_normal(Vector3(x*2.4,.30,1.).normalized())
			surface.add_vertex(Vector3(x,y,skin_depth(x,y)+.012))
	add_colored(head,surface,Color("#9e927f") if older else Color("#674438"))

func hair(head:Node3D,side:float)->void:
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for lock in 4:
		for row in 15:
			for col in 4:
				for corner:Vector2i in [Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]:
					var t:float=(row+corner.y)/15.
					var w:float=(col+corner.x)/4.
					var angle:=.56+.17*lock+.34*t+.083*sin(t*PI*1.5)+(.20-.10*t)*(w-.5)*(1.-t)
					var y:=.498-.020*lock-t*(.088+.017*lock)+.018*sin(w*PI)*sin(t*PI)
					var radius:=sqrt(maxf(.03,1.-pow((y-.25)/.34,2.)))
					var x:=side*(radius*.385+.009+.014*sin(w*PI))*sin(angle)
					var z:=.020+(radius*.342+.008+.014*sin(w*PI))*cos(angle)
					surface.set_normal(Vector3(x*2.4,(y-.25)*2.7,z*2.5).normalized())
					surface.set_color(Color("#644635").lerp(Color("#947058"),sin(w*PI)*(.21+.10*lock)))
					surface.add_vertex(Vector3(x,y,z))
	var m:=add_colored(head,surface,Color.WHITE)
	m.vertex_color_use_as_albedo=true;m.vertex_color_is_srgb=true

func add_colored(head:Node3D,s:SurfaceTool,color:Color)->StandardMaterial3D:
	var node:=MeshInstance3D.new()
	node.mesh=s.commit()
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=color;mat.roughness=.89
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	node.material_override=mat;head.add_child(node)
	return mat

func animate(blink:float,joy:float,look:Vector2)->void:
	for ink in eyes:
		ink.set_shader_parameter("eye_open",clampf(blink*(1.-smoothstep(.28,.93,joy)),.038,1.))
		ink.set_shader_parameter("glance",Vector2(-look.x*.18,clampf(-look.y*.28,-.13,.10)))
