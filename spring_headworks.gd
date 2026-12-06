extends Node3D

const Art := preload("res://workshop.gd")
const Stone := preload("res://quarry_stone.gd")
const Ascent := preload("res://spring_ascent.gd")

var a := Art.new()
var lever: Node3D
var slide: MeshInstance3D
var keeper:=preload("res://spring_sluice_keeper.gd").new()
var operator: Node3D
var hands: Array[Node3D] = []
var upward_flow := Ascent.new()
var flow_reach := 0.
var spout:Node3D
var clock:=0.
var gaze:Node3D
var flask:Node3D
var palm:Node3D
var grips: Array[Node3D] = []
var cable: MeshInstance3D
var guide: Node3D
var cradle:=preload("res://spring_cradle.gd").new()
var socket: Node3D

func bearing(parent: Node3D, pos: Vector3, radius: float, length: float, tint: String) -> MeshInstance3D:
	var pin := a.cyl(parent, pos, radius, radius, length, tint, 20)
	pin.rotation.x = PI / 2.0
	return pin

func build(head: Node3D) -> void:
	head.add_child(self)
	var stand := a.group(self, Vector3(-1.65,.4,-2.31))
	var foot := a.box(stand, Vector3(0, .06, 0), Vector3(.87, .20, .65), "#ab9472")
	foot.material_override = Stone.blocks("#ab9472","#837460")
	for side: float in [-1., 1.]:
		var cheek := a.box(stand, Vector3(side*.15,.39,0), Vector3(.20,.71,.27), "#415a58")
		cheek.rotation.z = side*.09
	lever = a.group(stand, Vector3(0,.68,0))
	bearing(stand, lever.position, .177, .42, "#9c7750")
	bearing(stand, lever.position + Vector3(0,0,-.23), .098,.07,"#d6ad72")
	a.beam(lever,Vector3(0,0,-.13),Vector3(0,.58,-.13),.062,"#be955d")
	var handle := a.group(lever,Vector3(0,.58,-.13))
	handle.rotation.y=.14
	a.beam(handle,Vector3(-.33,0,0),Vector3(.33,0,0),.047,"#654633")
	for side: float in [-1.,1.]:
		a.beam(handle,Vector3(side*.31,0,0),Vector3(side*.35,0,0),.074,"#c49a60")
		grips.append(a.group(handle,Vector3(side*.22,0,-.012)))
	# The rack running along the sill connects the pivot and penstock.
	slide=a.box(stand,Vector3(.81,.24,.075),Vector3(1.72,.075,.10),"#9f865d")
	operator = a.courier(self,true)
	operator.position = Vector3(-1.65,.42,-2.41)
	operator.rotation.y=-2.97
	var ledge:=a.box(self,Vector3(-1.48,.18,-2.16),Vector3(2.02,.45,1.27),"#b29775")
	ledge.material_override=Stone.blocks("#ad987f","#81745e")
	keeper.outfit(operator)
	for arm in keeper.arms:hands.append(arm.palm)
	# A fixed tackle above the hub takes the cargo weight during installation.
	socket=a.group(self,Vector3(.30,2.35,-1.73))
	cradle.build(a,socket)
	guide=a.group(self,Vector3(.30,4.94,-1.62))
	# The masonry saddle and triangular crane arm carry the hanging sheave.
	var pedestal:=a.box(self,Vector3(.78,4.58,-.46),Vector3(.79,.80,.79),"#ae9472")
	pedestal.material_override=Stone.blocks("#b6a389","#7d7664")
	var saddle:=Vector3(.78,4.86,-.46)
	var crown:=Vector3(.78,5.48,-.46)
	a.beam(self,saddle,crown,.13,"#815e43")
	a.beam(self,crown,guide.position,.092,"#785c43")
	a.beam(self,saddle,guide.position,.086,"#9d7951")
	a.box(self,Vector3(.78,5.04,-.46),Vector3(.32,.11,.30),"#59665e")
	bearing(guide,Vector3.ZERO,.19,.15,"#6e6855")
	cable=a.cyl(self,Vector3.ZERO,.032,.032,1.,"#9f7950",8)
	cable.hide()
	keeper.work(operator,grips,socket,null,socket,.20,0,false,0.,0.,0.)

func span(part:MeshInstance3D, start:Vector3, end:Vector3) -> void:
	var delta:=end-start
	part.position=(start+end)*.5
	part.quaternion=Quaternion(Vector3.UP,delta.normalized())
	part.scale.y=maxf(delta.length(),.001)

func present(opening:float, step:int, testing:bool, transfer:float, cargo:Node3D, arrival:float, gauge_float:Node3D=null, clock:float=0.) -> void:
	var amount:=opening if testing else (.58 if step>=3 else .20)
	lever.rotation.z=lerpf(.59,-.61,amount)
	slide.position.x=.81+.20*amount
	keeper.work(operator,grips,socket,gauge_float,cargo,opening,step,testing,transfer,arrival,clock)
	cable.visible=transfer>0.
	if cable.visible:
		span(cable,guide.position,to_local(cargo.to_global(Vector3(0,.91,0))))
	cradle.seat(step,transfer)

func connect_source(mouth:Node3D) -> void:
	spout=mouth;flask=mouth.get_parent();gaze=flask.get_parent().get_node("Gaze");palm=flask.get_parent().get_node("RestingHand")
	add_child(upward_flow)
	upward_flow.build(to_local(mouth.global_position),Vector3(-1.09,4.43,-1.23))

func feed(dt:float, testing:bool, pressure:float, step:int) -> void:
	var on:=step>=3 or (testing and pressure>.06)
	flow_reach=move_toward(flow_reach,1. if on else 0.,dt*(2.8 if on else 4.))
	upward_flow.visible=flow_reach>.001
	clock+=dt
	var lift:=clampf(pressure,0.,1.) if testing else (.67 if step>=3 else 0.)
	flask.rotation.z=-.30-.63*lift
	gaze.rotation.y=.32*lift
	gaze.rotation.x=-.14*lift
	palm.rotation.z=-.37*lift
	if upward_flow.visible:
		upward_flow.pulse(clock,flow_reach,to_local(spout.global_position)-upward_flow.base_mouth)