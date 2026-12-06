extends RefCounted

var art:=preload("res://workshop.gd").new()
var sail:MeshInstance3D
var sign:Node3D
static var deck_mesh:ArrayMesh
static var deck_finish:ShaderMaterial

func build(parent:Node3D,trade_color:=Color.TRANSPARENT)->void:
	var hull:=SurfaceTool.new();hull.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 24:
		for j in 12:
			for c:Vector2i in [Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(0,1)]:
				var u:float=(i+c.x)/24.;var a:=PI*(j+c.y)/12.
				var bow:=pow(absf(2.*u-1.),2.8);var width:=.89*pow(maxf(.003,sin(PI*u)),.69)
				hull.set_color(Color("#637f76") if j<2 or j>9 else (Color("#915c42") if j%2 else Color("#a67956")))
				hull.add_vertex(Vector3((u-.5)*5.65,.30+.37*bow-.83*sin(a),width*cos(a)))
	hull.generate_normals()
	var skin:=MeshInstance3D.new();skin.mesh=hull.commit();var m:=StandardMaterial3D.new();m.vertex_color_use_as_albedo=true;m.roughness=.82;m.cull_mode=BaseMaterial3D.CULL_DISABLED;skin.material_override=m;parent.add_child(skin)
	fit_deck(parent)
	for x:float in [-1.68,1.29]:
		var breadth:=.82*pow(sin(PI*(x/5.65+.5)),.69)
		var seat:=art.box(parent,Vector3(x,.46,0),Vector3(.21,.088,breadth*2.),"#9d7953")
		seat.material_override=deck_finish
		for side:float in [-1.,1.]:art.box(parent,Vector3(x,.382,side*breadth*.68),Vector3(.16,.14,.084),"#826447")
	art.beam(parent,Vector3(.46,.30,0),Vector3(.46,4.08,0),.067,"#8b6a47")
	art.beam(parent,Vector3(-1.49,2.35,.04),Vector3(1.44,4.00,.04),.052,"#aa8152")
	for side in [-1.,1.]:
		art.beam(parent,Vector3(.46,3.95,0),Vector3(side*2.46,.54,.19),.014,"#baad89")
		for i in 14:
			var a:=i/14.;var b:=(i+1)/14.
			art.beam(parent,rail(a,side),rail(b,side),.041,"#d4a367")
	var cloth:=SurfaceTool.new();cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 14:
		for j in 12:
			for c:Vector2i in [Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(0,1)]:
				var u:float=(i+c.x)/14.;var v:float=(j+c.y)/12.
				var top:=Vector3(lerpf(-1.45,1.40,u),lerpf(2.35,3.97,u),.04)
				var foot:=Vector3(lerpf(-1.17,.92,u),lerpf(1.18,1.43,u),.14)
				var vertex:=top.lerp(foot,v);vertex.z+=.34*sin(PI*u)*sin(PI*v)
				cloth.set_uv(Vector2(u,v));cloth.add_vertex(vertex)
	var finish:=ShaderMaterial.new()
	finish.shader=preload("res://island_sailcloth.gdshader")
	finish.set_shader_parameter("family",trade_color.a<=0.)
	finish.set_shader_parameter("pigment",Color("#af4334") if trade_color.a<=0. else trade_color)
	cloth.generate_normals();sail=MeshInstance3D.new();sail.mesh=cloth.commit();sail.material_override=finish;parent.add_child(sail)
	sign=art.group(parent,Vector3(1.8,.50,0))
	art.beam(sign,Vector3.ZERO,Vector3.UP*.70,.033,"#8d7251")
	var bulb:=art.ball(sign,Vector3.UP*.65,Vector3(.22,.28,.22),"#ffcc81")
	var glass:=StandardMaterial3D.new();glass.albedo_color=Color("#ffdda3");glass.emission_enabled=true;glass.emission=Color("#ffc46e");glass.emission_energy_multiplier=1.6;bulb.material_override=glass

func fit_deck(parent:Node3D)->void:
	if not deck_mesh:
		var boards:=SurfaceTool.new()
		boards.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 32:
			for corner:Vector2i in [Vector2i(0,-1),Vector2i(1,-1),Vector2i(1,1),Vector2i(0,-1),Vector2i(1,1),Vector2i(0,1)]:
				var along:=float(i+corner.x)/32.
				var edge:=rail(along,float(corner.y))
				boards.set_normal(Vector3.UP)
				boards.add_vertex(Vector3(edge.x,edge.y-.052,edge.z*.962))
		deck_mesh=boards.commit()
		deck_finish=ShaderMaterial.new()
		deck_finish.shader=preload("res://westwind_deck.gdshader")
		deck_finish.set_shader_parameter("timber",preload("res://art/westwind_timber.jpg"))
		deck_finish.set_shader_parameter("wood",Color("#ab8861"))
		deck_finish.set_shader_parameter("part_to_truck",Transform3D.IDENTITY)
	var planking:=MeshInstance3D.new()
	planking.mesh=deck_mesh;planking.material_override=deck_finish;parent.add_child(planking)

func rail(u:float,side:float)->Vector3:
	return Vector3((u-.5)*5.65,.315+.37*pow(absf(2.*u-1.),2.8),side*.89*pow(maxf(.003,sin(PI*u)),.69))

