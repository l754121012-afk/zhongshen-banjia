extends RefCounted

var art:=preload("res://workshop.gd").new()

func build(rig)->void:
	var steel:=StandardMaterial3D.new()
	steel.albedo_color=Color("#5c6964");steel.roughness=.62;steel.metallic=.49
	var stock:=preload("res://dock_joinery.gd").wood("#65807c")
	var pad:Vector3=rig.pad
	var axis:Vector3=rig.axis
	var timber:=preload("res://dock_joinery.gd").wood("#b39b73")
	for piece in rig.get_children():
		if piece is MeshInstance3D and piece.position.distance_to(pad-Vector3.UP*.055)<.013:
			piece.material_override=timber
			break
	var face:=ShaderMaterial.new()
	face.shader=preload("res://port_landing_cloth.gdshader")
	face.set_shader_parameter("flax",preload("res://art/lodge_gravel.jpg"))
	rig.cushion.get_child(0).material_override=face
	for end:Vector3 in [rig.start-axis*2.4,pad+axis*2.4]:
		var crown:=Vector3(end.x,pad.y,end.z)
		for piece in rig.get_children():
			if piece is MeshInstance3D and piece.position.distance_to(crown+Vector3.UP*5.7)<.012:
				piece.material_override=stock;break
		for side:float in [-1.,1.]:
			var rail:=axis.cross(Vector3.UP)*side
			var foot:=crown+rail*2.05
			var post:=art.group(rig,foot)
			post.rotation.y=atan2(-axis.z,axis.x)
			var upright:=art.box(post,Vector3.UP*2.84,Vector3(.235,5.68,.255),"#5a7976")
			upright.material_override=stock
			art.box(post,Vector3.UP*.088,Vector3(.49,.167,.50),"#8f9183").material_override=steel
			art.box(post,Vector3.UP*.33,Vector3(.285,.42,.302),"#606a65").material_override=steel
			for sx:float in [-.17,.17]:
				for sz:float in [-.17,.17]:
					art.cyl(post,Vector3(sx,.178,sz),.036,.037,.040,"#887854",6)
			for height:float in [1.04,4.95]:
				art.box(post,Vector3.UP*height,Vector3(.264,.092,.279),"#59655f").material_override=steel
			art.beam(rig,foot+Vector3.UP*4.47,foot-rail*.89+Vector3.UP*5.66,.095,"#6f7966")
