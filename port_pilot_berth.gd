extends Node3D

# This scene lives in harbour coordinates. The pilot's hands and the moving
# deck are transformed into the same space as the stone bollard.
const BERTH:=Vector3(5.,-.6,21.)
const POST:=Vector3(5.,.71,16.8)
const CAST_AT:=7.05
const CATCH_AT:=7.89
var land
var loop:MeshInstance3D
var strands:Array[MeshInstance3D]=[]
var art:=preload("res://workshop.gd").new()

func build(coast)->void:
	land=coast
	loop=art.ring(self,Vector3.ZERO,.49,.036,"#c79b60")
	for i in 8:strands.append(art.cyl(self,Vector3.ZERO,.034,.034,1.,"#c79b60",8))
	hide()

func pose(t:float,clock:float)->void:
	show()
	var approach:=smoothstep(1.65,9.45,t)
	var from:Vector3=land.boat_from
	var first:=Vector3(23.,-.68,40.)
	var last:=Vector3(17.,-.60,21.2)
	var bow:=from.bezier_derivative(first,last,BERTH,approach)
	var vessel:Node3D=land.ferry
	vessel.position=from.bezier_interpolate(first,last,BERTH,approach)+Vector3.UP*sin(clock*1.2)*.075
	vessel.rotation.y=atan2(-bow.z,bow.x)
	vessel.rotation.z=sin(clock*.83)*lerpf(.023,.009,approach)
	var reef:=smoothstep(5.4,8.55,t)
	land.architecture.sail.scale.y=lerpf(1.,.10,reef)
	land.architecture.sail.position.y=4.4*(1.-land.architecture.sail.scale.y)
	land.architecture.furled.visible=reef>.55
	var wash:=sin(PI*approach)
	for foam:MeshInstance3D in land.architecture.wake:
		foam.visible=wash>.04
		foam.scale.x=2.2*wash
	var sailor:Node3D=land.captain
	var step:=smoothstep(5.7,6.86,t)
	sailor.position=Vector3(1.,.2,0).lerp(Vector3(.75,.2,1.94),step)
	var stride:=sin(step*TAU*2.)*sin(PI*step)
	sailor.get_node("LegL").rotation.x=.48*stride
	sailor.get_node("LegR").rotation.x=-.48*stride
	sailor.rotation.y=lerp_angle(-.94,.13,step)
	var windup:=smoothstep(6.47,6.99,t)
	var cast:=smoothstep(6.99,7.20,t)
	var relax:=smoothstep(7.32,8.22,t)
	sailor.get_node("ArmR").rotation.x=-.22+.58*windup-1.85*cast+1.23*relax
	sailor.get_node("ArmR").rotation.z=-.09-.28*windup+.30*cast
	var hand:=to_local(sailor.get_node("ArmR").to_global(Vector3(0,-.46,.07)))
	var travel:=clampf((t-CAST_AT)/(CATCH_AT-CAST_AT),0.,1.)
	var cinch:=smoothstep(CATCH_AT,CATCH_AT+.42,t)
	loop.position=hand.lerp(POST,travel)+Vector3.UP*(sin(PI*travel)*1.12+.46*(travel-cinch))
	loop.rotation.x=lerpf(1.12,0.,travel)
	loop.scale=Vector3.ONE*lerpf(.62,1.30,smoothstep(0.,.6,travel))
	loop.scale*=lerpf(1.,.48,cinch)
	var base:=to_local(vessel.to_global(Vector3(.66,.71,2.48)))
	var tip:=loop.position+Vector3.BACK*.49*loop.scale.z
	var previous:=base
	var slack:float=lerpf(.09,.44,sin(PI*travel))+.12*(1.-cinch)
	for i in strands.size():
		var u:=float(i+1)/strands.size()
		var next:=base.lerp(tip,u)+Vector3.DOWN*sin(PI*u)*slack
		var span:=next-previous
		var piece:=strands[i]
		piece.position=(next+previous)*.5
		piece.scale.y=maxf(.001,span.length())
		if span.length_squared()>.000001:piece.quaternion=Quaternion(Vector3.UP,span.normalized())
		previous=next
