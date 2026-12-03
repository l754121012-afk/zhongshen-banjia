extends RefCounted

# The same bronze mount is carried, fitted to the wheel and seen on a later visit.
func build(art, part:Node3D)->Node3D:
	var basin:Node3D=art.group(part,Vector3(0,.64,0))
	art.cyl(basin,Vector3.UP*.13,.31,.52,.32,"#e6ce99",18)
	art.ring(basin,Vector3.UP*.29,.49,.052,"#b58753")
	art.cyl(basin,Vector3.UP*.284,.435,.435,.025,"#388e91",24)
	var spring:Node3D=art.group(basin,Vector3.UP*.3)
	# Face and coronet rise out of the water with the same shell shape on all three props.
	art.ball(spring,Vector3(0,.27,0),Vector3(.45,.53,.40),"#b6dbcb")
	for side in [-1.,1.]:
		var curl:MeshInstance3D=art.ball(spring,Vector3(side*.19,.30,.0),Vector3(.13,.42,.22),"#429c98")
		curl.rotation.z=side*.22
		art.ball(spring,Vector3(side*.096,.28,.177),Vector3(.039,.043,.025),"#335762")
	for i in 5:
		var petal:MeshInstance3D=art.ball(spring,Vector3((i-2)*.072,.53-.02*abs(i-2),-.037),Vector3(.104,.16,.094),"#e3d9a8")
		petal.rotation.z=-(i-2)*.20
	spring.scale=Vector3.ONE*1.35
	var shawl:MeshInstance3D=art.ball(spring,Vector3(0,.055,0),Vector3(.51,.27,.38),"#408e8c")
	shawl.rotation.z=.13
	for sign_x in [-1.,1.]:
		var arm:Node3D=art.group(spring,Vector3(sign_x*.20,.12,0))
		arm.name="RiverHand" if sign_x>0 else "RestingHand"
		art.beam(arm,Vector3.ZERO,Vector3(sign_x*.22,-.06,.18),.060,"#b6dbcb")
		art.ball(arm,Vector3(sign_x*.24,-.045,.19),Vector3(.11,.10,.13),"#c4e5d5")
	return spring
