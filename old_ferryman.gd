extends RefCounted

const Cloth=preload("res://work_cloth.gd")
var art:=preload("res://workshop.gd").new()

func dress(actor:Node3D)->void:
	for pigment in ["head_E7D8B9","head_E4A647","head_BC5849","head_B95747","body_A76C47","body_C29564","body_B95747","body_E7D8B9"]:
		var part:=actor.find_child(pigment,true,false) as MeshInstance3D
		if part:part.hide()
	var jacket:=actor.find_child("body_267A73",true,false) as MeshInstance3D
	jacket.material_override=Cloth.linen("#4b6270")
	var headwear:Node3D=actor.get_meta(&"headwear_pattern")
	var cap:=SurfaceTool.new()
	cap.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings:Array[Vector3]=[
		Vector3(.352,1.785,.312),Vector3(.389,1.795,.335),Vector3(.395,1.885,.344),
		Vector3(.368,1.894,.315),Vector3(.354,1.942,.31),Vector3(.285,1.997,.25),
		Vector3(.140,2.041,.127),Vector3(.011,2.052,.010)]
	for row in rings.size()-1:
		for i in 48:
			for k:Vector2i in [Vector2i(0,0),Vector2i(0,1),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(1,0)]:
				var u:=float(i+k.y)/48.
				var a:=u*TAU
				var r:=rings[row+k.x]
				var tilt:=.055*cos(a)+.021*sin(a)
				var crown:=smoothstep(1.89,2.05,r.y)
				cap.set_uv(Vector2(u,(r.y-1.785)*3.3))
				cap.add_vertex(Vector3(r.x*sin(a)-crown*.075,r.y+tilt*(1.-crown),r.z*cos(a)-.03-.084*crown))
	cap.generate_normals()
	var knit:=MeshInstance3D.new()
	knit.mesh=cap.commit()
	knit.material_override=Cloth.linen("#94573c")
	knit.position.y=-.082
	headwear.add_child(knit)
	for side:float in [-1.,1.]:
		var sideburn:=art.ball(actor,Vector3(side*.316,1.574,-.024),Vector3(.147,.293,.286),"#9b9789")
		sideburn.rotation.z=side*.24

func fit_face(pose)->void:
	var head:Node3D=pose.head
	var skin:=head.get_node("head_E5AD80") as MeshInstance3D
	preload("res://inn_potter_portrait.gd").new().refine_face(skin)
	var windburn:=ShaderMaterial.new()
	windburn.shader=preload("res://inn_potter_skin.gdshader")
	windburn.set_shader_parameter("face",true)
	windburn.set_shader_parameter("pigment",Color("#cc9b7a"))
	windburn.set_shader_parameter("profile",1.13)
	windburn.set_shader_parameter("weathering",1.0)
	skin.material_override=windburn
	for pigment in ["head_DB9770","head_D99473"]:head.get_node(pigment).hide()
	head.scale*=Vector3(.93,1.07,.92)
	pose.surface_eyes=preload("res://inn_potter_eyes.gd").new()
	pose.surface_eyes.fit(head,true)
	pose.lids.hide();pose.brow_l.hide();pose.brow_r.hide()
	# Narrow whiskers taper towards the jaw, so the mouth stays visible while he talks.
	for side:float in [-1.,1.]:
		var lock:=SurfaceTool.new()
		lock.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 14:
			for k:Vector2i in [Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]:
				var t:=float(i+k.x)/14.
				var x:=side*(.017+.146*t)
				var y:=.188-.036*t-.012*t*t+float(k.y)*(.020+.014*sin(t*PI))*(1.-t)
				var z:=.020+.335*sqrt(maxf(.01,1.-pow(x/.38,2.)-pow((y-.25)/.34,2.)))+.019
				lock.set_normal(Vector3(x*2.,-.10,1.).normalized())
				lock.add_vertex(Vector3(x,y,z))
		var whisker:=MeshInstance3D.new()
		whisker.mesh=lock.commit()
		var silver:=StandardMaterial3D.new()
		silver.cull_mode=BaseMaterial3D.CULL_DISABLED
		silver.albedo_color=Color("#bdad91");silver.roughness=.88
		whisker.material_override=silver
		head.add_child(whisker)
