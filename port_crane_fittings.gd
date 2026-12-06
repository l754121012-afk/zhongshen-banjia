extends RefCounted

var art:=preload("res://workshop.gd").new()
var bindings:Array[Node3D]=[]
var tail_root:Node3D
var tails:Array[Node3D]=[]
var rope_ink:=ShaderMaterial.new()

func fit(gantry)->void:
	raise_header(gantry.bay.land.harbor_frame)
	preload("res://white_sail_gear.gd").new().build(gantry)
	var start:Vector3=gantry.start
	var pad:Vector3=gantry.pad
	var axis:Vector3=gantry.axis
	var center:Vector3=Vector3(start.x,pad.y+5.7,start.z)+axis*gantry.length*.5
	var span:float=gantry.length+4.8
	# Replace the plain round spanning pole, leaving each portal leg and brace intact.
	for piece in gantry.get_children():
		if piece is MeshInstance3D and piece.position.distance_to(center)<.01:
			piece.hide()
	var rail:=art.group(gantry,center)
	rail.rotation.y=atan2(-axis.z,axis.x)
	var painted_stock:=ShaderMaterial.new()
	painted_stock.shader=preload("res://port_crane_stock.gdshader")
	art.box(rail,Vector3.ZERO,Vector3(span,.31,.25),"#29575a").material_override=painted_stock
	for at in [-.32,.02,.36]:
		var shoe:=art.group(rail,Vector3(span*at,0,0))
		art.box(shoe,Vector3.ZERO,Vector3(.28,.31,.27),"#3e5550")
		for side in [-1.,1.]:
			for bolt in [-1.,1.]:
				art.cyl(shoe,Vector3(bolt*.081,0,side*.143),.031,.031,.02,"#ab9163",10).rotation.x=PI*.5
	art.box(rail,Vector3.UP*.157,Vector3(span+.08,.065,.30),"#49695e")
	art.box(rail,Vector3.DOWN*.151,Vector3(span,.064,.28),"#263f42")
	for end in [-1.,1.]:
		var post:float=span*.5*end
		art.box(rail,Vector3(post-end*.19,0,0),Vector3(.13,.36,.32),"#a48251")
		for side in [-1.,1.]:
			art.beam(rail,Vector3(post,-.92,side*2.05),Vector3(post-end*.77,-.17,side*.12),.085,"#4e6962")
	tail_root=art.group(gantry.bay.yoke)
	tail_root.hide()
	for side in [-1.,1.]:
		var tied:=Vector3(0,0,side*.89)
		for lap in 4:
			art.ring(tail_root,tied+Vector3.BACK*((lap-1.5)*.041),.105,.022,"#bca172").rotation.x=PI*.5
		var loose:=art.group(tail_root,tied+Vector3(.080,-.027,side*.075))
		tails.append(loose)
		var bend:=Vector3(.031,-.231,side*.030)
		var end:=Vector3(.061,-.445,side*.085)
		art.beam(loose,Vector3.ZERO,bend,.034,"#ae8a58")
		art.beam(loose,bend,end,.031,"#bda072")
		art.cyl(loose,end,.046,.040,.075,"#6d6650",10)
	# One continuous twisted hemp fall has a cream-lit edge against painted wood.
	rope_ink.shader=preload("res://port_crane_hemp.gdshader")
	gantry.rope.material_override=rope_ink
	gantry.rope.scale.x=1.20
	gantry.rope.scale.z=1.20
	var ink:=art.material("#264448")
	art.ring(gantry.landing_sight,Vector3.DOWN*.007,.208,.034,"#2f443e").material_override=ink
	for side in [-1.,1.]:
		for dir in [Vector3.RIGHT,Vector3.BACK]:
			var t:Vector3=dir*side
			art.beam(gantry.landing_sight,t*.19+Vector3.UP*.018,t*.32+Vector3.UP*.018,.020,"#f9d798")
	for i in 4:
		var a:=TAU*(i+.5)/4.
		var radial:=Vector3(cos(a),0,sin(a))
		var clamp_node:=art.group(gantry,pad+radial*.65+Vector3.UP*.062)
		clamp_node.rotation.y=atan2(radial.x,radial.z)
		bindings.append(clamp_node)
		art.box(clamp_node,Vector3(0,.01,-.14),Vector3(.105,.044,.30),"#8c7558")
		art.box(clamp_node,Vector3(0,.038,-.255),Vector3(.12,.038,.087),"#557e76")
		art.cyl(clamp_node,Vector3.UP*.045,.073,.073,.055,"#b29467",12)

func load_cushion(weight:float)->void:
	for binding in bindings:binding.rotation.x=-.60*weight
# Leave air between the carried crown at working height and the permanent
# bell frame. Its hanging cheek plates still carry the fixed lift block.
func raise_header(frame:Node3D)->void:
	for piece in frame.get_children():
		if piece is MeshInstance3D and absf(piece.position.y-4.33)<.02:
			piece.position.y+=.90
			break
	for side in [-1.,1.]:
		var z:float=side*1.47
		art.beam(frame,Vector3(0,4.20,z),Vector3(0,5.26,z),.181,"#856447")
		art.cyl(frame,Vector3(0,4.26,z),.198,.198,.19,"#48625b",12)
		art.beam(frame,Vector3(0,4.54,z),Vector3(0,5.13,z-side*.46),.087,"#8d765a")
	for side in [-1.,1.]:
		var x:float=-.12+side*.108
		art.beam(frame,Vector3(x,4.36,0),Vector3(x,5.19,0),.043,"#625c4e")
	art.beam(frame,Vector3(-.28,4.37,0),Vector3(.04,4.37,0),.066,"#ae8d5b")
func drape(sway:float,ringing:float)->void:
	for i in tails.size():
		var tail:=tails[i]
		tail.rotation.x=(.13 if i==0 else -.17)+sway*.16+ringing*(1. if i==0 else -.78)
		tail.rotation.z=-.12+.23*sway+ringing*.54