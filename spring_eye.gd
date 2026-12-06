extends RefCounted

# The same bronze mount is carried, fitted to the wheel and seen on a later visit.
func build(art, part:Node3D)->Node3D:
	var basin:Node3D=art.group(part,Vector3(0,.64,0))
	art.cyl(basin,Vector3.UP*.13,.31,.52,.32,"#e6ce99",18)
	art.ring(basin,Vector3.UP*.29,.49,.052,"#b58753")
	art.cyl(basin,Vector3.UP*.284,.435,.435,.025,"#388e91",24)
	var spring:Node3D=art.group(basin,Vector3.UP*.3)
	var gaze:Node3D=art.group(spring);gaze.name="Gaze"
	var relief:=MeshInstance3D.new()
	relief.mesh=preload("res://arethusa_portrait.gd").assemble()
	gaze.add_child(relief)
	gaze.position.y=.032;gaze.scale=Vector3.ONE*.88
	spring.scale=Vector3.ONE*1.35
	var shawl:=MeshInstance3D.new()
	shawl.mesh=preload("res://arethusa_portrait.gd").drapery()
	spring.add_child(shawl)
	for sign_x in [-1.,1.]:
		var arm:Node3D=art.group(spring,Vector3(sign_x*.20,.12,0))
		arm.name="RiverHand" if sign_x>0 else "RestingHand"
		art.beam(arm,Vector3.ZERO,Vector3(sign_x*.22,-.06,.18),.060,"#b6dbcb")
		art.ball(arm,Vector3(sign_x*.24,-.045,.19),Vector3(.11,.10,.13),"#c4e5d5")
	# The water bearer has a ceramic ewer. On the wheel this lip feeds the
	# flume; the same object arrives on the truck before the spring is opened.
	var tide_jar:Node3D=art.jar(spring,Vector3(.32,-.04,.15),.40,"#a97957")
	tide_jar.rotation.z=-.66
	art.ring(tide_jar,Vector3.UP*.65,.404,.032,"#427c73")
	art.ring(tide_jar,Vector3.UP*.73,.382,.012,"#e4c693")
	art.ring(tide_jar,Vector3.UP*.56,.425,.014,"#d7b784")
	var lip:=Node3D.new();tide_jar.add_child(lip);lip.position=Vector3.UP*1.14;lip.name="Mouth"
	tide_jar.name="Ewer"
	var clasp:MeshInstance3D=art.ball(spring,Vector3(0,.10,.174),Vector3(.10,.115,.042),"#d7ac62")
	clasp.rotation.z=.12
	return spring
