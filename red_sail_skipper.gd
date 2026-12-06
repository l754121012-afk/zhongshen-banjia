extends RefCounted

var art:=preload("res://workshop.gd").new()
var pose:=preload("res://speaker_pose.gd").new()

func dress(actor:Node3D)->void:
	for pigment in ["head_E7D8B9","head_E4A647","head_BC5849","head_B95747","body_A76C47","body_C29564","body_B95747","body_E7D8B9","body_267A73"]:
		var old_part:=actor.find_child(pigment,true,false) as MeshInstance3D
		if old_part:old_part.hide()
	var smock:=SurfaceTool.new()
	smock.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Wide oilskin shoulders, a short front and a dropped tail leave the legs free.
	var cut:Array[Vector3]=[Vector3(.135,1.38,.122),Vector3(.195,1.34,.16),
		Vector3(.362,1.25,.230),Vector3(.369,1.18,.247),
		Vector3(.307,.94,.258),Vector3(.321,.77,.271),Vector3(.352,.67,.283)]
	for row in cut.size()-1:
		for i in 42:
			for k:Vector2i in [Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]:
				var u:=float(i+k.x)/42.
				var a:=u*TAU
				var r:=cut[row+k.y]
				var bottom:=1.-smoothstep(.65,.92,r.y)
				var flap:=.015*cos(5.*a+.35)*bottom
				smock.set_uv(Vector2(u,float(row+k.y)/6.))
				smock.add_vertex(Vector3((r.x+flap)*sin(a),r.y-.11*bottom*maxf(0.,-cos(a)),(r.z+flap)*cos(a)))
	smock.generate_normals()
	smock.generate_tangents()
	var oilskin:=MeshInstance3D.new()
	oilskin.mesh=smock.commit()
	var cloth:=ShaderMaterial.new()
	cloth.shader=preload("res://bell_sailcloth.gdshader")
	cloth.set_shader_parameter("flax",preload("res://art/kiln_linen.png"))
	cloth.set_shader_parameter("dye",Color("#bd824b"))
	cloth.set_shader_parameter("hem",Color("#58483b"))
	cloth.set_shader_parameter("hem_height",.27)
	cloth.set_shader_parameter("hem_width",.015)
	oilskin.material_override=cloth;actor.add_child(oilskin)
	var collar:=art.ring(actor,Vector3(0,1.323,.017),.165,.044,"#704137")
	collar.scale=Vector3(1.,.85,.82)
	var knot:=art.ball(actor,Vector3(-.075,1.24,.166),Vector3(.109,.177,.073),"#b44f3b")
	knot.rotation.z=-.33
	var hair:=art.ball(actor,Vector3(0,1.736,-.059),Vector3(.748,.426,.636),"#4e463c")
	hair.rotation.x=.17
	for side:float in [-1.,1.]:
		var temple:=art.ball(actor,Vector3(side*.319,1.594,-.04),Vector3(.128,.247,.217),"#645846")
		temple.rotation.z=side*.21
	pose.bind(actor,2.66)
	var head:Node3D=pose.head
	var skin:=head.get_node("head_E5AD80") as MeshInstance3D
	preload("res://inn_potter_portrait.gd").new().refine_face(skin)
	var finish:=ShaderMaterial.new()
	finish.shader=preload("res://inn_potter_skin.gdshader")
	finish.set_shader_parameter("face",true)
	finish.set_shader_parameter("profile",.75)
	finish.set_shader_parameter("pigment",Color("#d3a682"))
	skin.material_override=finish
	head.get_node("head_DB9770").hide();head.get_node("head_D99473").hide()
	pose.surface_eyes=preload("res://inn_potter_eyes.gd").new()
	pose.surface_eyes.fit(head)
	pose.lids.hide();pose.brow_l.hide();pose.brow_r.hide()
