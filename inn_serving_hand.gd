extends RefCounted

# A pair of working arms, in the potter's local coordinates. The hand target
# describes the grip; the elbow follows its own bend plane outside the apron.
const Art := preload("res://workshop.gd")
var art:=Art.new()
var root:Node3D
var shoulder:=Vector3.ZERO
var side:=1.
var upper:Node3D
var fore:Node3D
var palm:Node3D
var thumb:Node3D
var fingers:Array[Node3D]=[]
var fingertips:Array[Node3D]=[]

func fit(actor:Node3D,handedness:float)->void:
	side=handedness
	root=art.group(actor)
	shoulder=Vector3(side*.38,1.18,0)
	upper=art.group(root)
	fore=art.group(root)
	var cloth:=ShaderMaterial.new()
	cloth.shader=preload("res://inn_potter_linen.gdshader")
	cloth.set_shader_parameter("linen",preload("res://art/kiln_linen.png"))
	cloth.set_shader_parameter("dye",Color("#56797b"))
	var rolled:=cloth.duplicate() as ShaderMaterial
	rolled.set_shader_parameter("dye",Color("#be603f"))
	rolled.set_shader_parameter("woven_band",true)
	var sleeve:=art.ball(upper,Vector3(0,.50,0),Vector3(.30,1.18,.306),"#56797b")
	sleeve.material_override=cloth
	var roll:=art.cyl(upper,Vector3(0,.83,0),.147,.134,.32,"#bd6749",20)
	roll.material_override=rolled
	art.ball(fore,Vector3(0,.47,0),Vector3(.193,1.16,.18),"#d69770")
	palm=art.group(root)
	art.ball(palm,Vector3(0,0,-.028),Vector3(.164,.10,.18),"#dd9c75")
	for i in 4:
		var digit:=art.group(palm,Vector3(side*(i-1.5)*.034,0,.022-absf(i-1.1)*.014))
		art.ball(digit,Vector3(0,0,.036),Vector3(.044,.051,.098),"#dfa07a")
		var tip:=art.group(digit,Vector3(0,0,.077))
		art.ball(tip,Vector3(0,.003,.022),Vector3(.040,.044,.067),"#e5a781")
		fingers.append(digit);fingertips.append(tip)
	thumb=art.group(palm,Vector3(-side*.057,.016,-.006))
	art.ball(thumb,Vector3(-side*.018,0,.037),Vector3(.059,.061,.103),"#e5a781")
	root.hide()

func align_link(link:Node3D,a:Vector3,b:Vector3)->void:
	var y:=(b-a).normalized()
	var x:=y.cross(Vector3.FORWARD).normalized()
	if x.length_squared()<.1:x=Vector3.RIGHT
	link.transform=Transform3D(Basis(x,y*maxf(.01,a.distance_to(b)),x.cross(y)),a)

func reach(target:Vector3,grip:float,roll:float,pitch:float)->void:
	root.show()
	palm.rotation=Vector3(pitch,side*.12,side*roll)
	var wrist:=target+palm.basis*Vector3(0,0,-.073)
	var delta:=wrist-shoulder
	var distance:=maxf(.001,delta.length())
	var axis:=delta/distance
	var pole:=Vector3(side*.76,-.83,-.19)
	pole=(pole-axis*pole.dot(axis)).normalized()
	var half:=distance*.5
	var elbow:=shoulder+axis*half+pole*sqrt(maxf(.006,.375*.375-half*half))
	align_link(upper,shoulder,elbow)
	align_link(fore,elbow,wrist)
	palm.position=target
	for i in 4:
		fingers[i].rotation.x=lerpf(-.10,-.54,grip)
		fingertips[i].rotation.x=lerpf(-.18,-.96,grip)
	thumb.rotation=Vector3(-.43-.48*grip,-side*(.58-.27*grip),side*(.2+.37*grip))
