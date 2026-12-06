extends Node3D

# The quay hand receives the driver's load. The player still runs the trolley;
# the hand tends the side line and keeps clear of the bell's path to the pad.
const Art=preload("res://workshop.gd")
const Grip=preload("res://port_haul_grip.gd")
var art:=Art.new()
var person:Node3D
var left:Node3D
var right:Node3D
var head:Node3D
var near_hand:Grip
var tail_hand:Grip
var line_sections:Array[MeshInstance3D]=[]
var hand_span:MeshInstance3D
var tail:MeshInstance3D
var coil:Node3D
var rope_ink:=ShaderMaterial.new()
var signal_palm:Node3D
var cuff_flag:MeshInstance3D
var closed_parts:Array[MeshInstance3D]=[]
var flag_lag:=0.
var last_wrist_height:=0.
var taking:=0.
var action_distance:=0.
var last_travel:=0.
var release_from:=Vector3.ZERO
var rest_time:=0.

func recruit()->void:
	person=art.courier(self,true)
	person.name="QuayRigger"
	head=person.find_child("Gaze",true,false)
	left=person.get_node("ArmL")
	right=person.get_node("ArmR")
	preload("res://old_ferryman.gd").new().dress(person)
	for part:MeshInstance3D in person.find_children("body_267A73","MeshInstance3D",true,false):
		part.material_override=preload("res://work_cloth.gd").linen("#bb9150")
	# Pale cuffs let the driver read a raised hand against the harbour roofs.
	for arm in [left,right]:
		var roll:=art.cyl(arm,Vector3(.004,-.190,-.008),.117,.125,.129,"#e8cba1",18)
		roll.material_override=preload("res://work_cloth.gd").linen("#dac199")
	var kerchief:=art.group(person,Vector3(0,1.258,0))
	art.cyl(kerchief,Vector3.ZERO,.164,.133,.100,"#914e3e",16)
	var tie:=art.box(kerchief,Vector3(-.072,-.087,.137),Vector3(.087,.194,.040),"#a05742")
	tie.rotation.z=-.32
	signal_palm=art.group(right,Vector3(0,-.398,.028))
	for pigment in ["body_9F6B46","body_B68352"]:
		closed_parts.append(right.find_child(pigment,true,false) as MeshInstance3D)
	art.ball(signal_palm,Vector3(0,-.053,.004),Vector3(.162,.153,.070),"#a4734d")
	for i in 4:
		var x:=(i-1.5)*.042
		var finger:=art.ball(signal_palm,Vector3(x,-.158+.016*absf(i-1.1),.012),Vector3(.041,.138-.014*absf(i-1.1),.042),"#be9266")
		finger.rotation.z=.10*(i-1.5)
	var thumb:=art.ball(signal_palm,Vector3(-.086,-.070,.020),Vector3(.046,.117,.055),"#be9266")
	thumb.rotation.z=-.64
	preload("res://coastal_craft.gd").new().batch(signal_palm)
	cuff_flag=MeshInstance3D.new()
	var cloth:=SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 7:
		for col in 6:
			for uv:Vector2i in [Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]:
				var u:=float(col+uv.x)/6.
				var v:=float(row+uv.y)/7.
				var x:=.040+v*.275+(u-.5)*(.029+.295*v)
				var y:=-v*(.33+.20*(1.-u))
				cloth.set_uv(Vector2(u,v))
				cloth.set_normal(Vector3(.07,.16,1.).normalized())
				cloth.add_vertex(Vector3(x,y,.012*sin(v*PI*1.8+u*4.6)))
	cuff_flag.mesh=cloth.commit()
	var fabric:=ShaderMaterial.new()
	fabric.shader=preload("res://port_signal_cloth.gdshader")
	fabric.set_shader_parameter("linen",preload("res://art/kiln_linen.png"))
	cuff_flag.material_override=fabric
	add_child(cuff_flag)
	near_hand=Grip.new();tail_hand=Grip.new()
	add_child(near_hand);add_child(tail_hand)
	near_hand.fit(right,1.,"#bb9150");tail_hand.fit(left,-1.,"#bb9150")
	near_hand.hide();tail_hand.hide()
	rope_ink.shader=preload("res://port_crane_hemp.gdshader")
	for i in 9:line_sections.append(strand(.033))
	hand_span=strand(.033);tail=strand(.030)
	coil=art.group(self)
	for i in 3:
		var bight:=art.ring(coil,Vector3(.009*i,-.094,-.020*i),.130+.012*i,.023,"#bd9468")
		bight.rotation.x=PI*.5+.13*i
		bight.scale.y=1.36
		bight.material_override=rope_ink

func strand(radius:float)->MeshInstance3D:
	var mesh:=art.cyl(self,Vector3.ZERO,radius,radius,1.,"#b99568",10)
	mesh.material_override=rope_ink
	return mesh

func span(mesh:Node3D,a:Vector3,b:Vector3)->void:
	var delta:=b-a
	mesh.position=(a+b)*.5
	mesh.scale.y=maxf(.001,delta.length())
	if delta.length_squared()>.000001:mesh.quaternion=Quaternion(Vector3.UP,delta.normalized())

func observe(game,crane,dt:float)->void:
	var in_port:bool=game.stage in ["dock","berthing","crane","ring","arrival","ledger","invite"] or (game.stage=="drive" and game.pos.x>game.END-37.)
	visible=in_port
	if not visible:return
	if not person:recruit()
	var working:bool=game.stage=="crane"
	var mounted:bool=game.stage in ["ring","arrival","ledger","invite"]
	var progress:=clampf(float(crane.trolley)/crane.length,0.,1.) if working else (1. if mounted else 0.)
	if working:
		action_distance+=absf(progress-last_travel)*crane.length
	else:
		action_distance=0.
	last_travel=progress
	var path:Vector3=crane.start.lerp(crane.pad,progress)
	var azimuth:=lerpf(.17,2.63,smoothstep(.06,.82,progress))
	var reach:=lerpf(2.14,3.18,smoothstep(.03,.69,progress))
	var clear_deck:bool=mounted or (working and crane.phase=="mount")
	if clear_deck:
		rest_time=minf(rest_time+dt,1.35)
	else:
		rest_time=0.
	var retreat:=smoothstep(.14,1.35,rest_time)
	var stance:=path+Vector3(sin(azimuth)*reach+retreat*.26,0,cos(azimuth)*reach+retreat*.86)
	stance.y=game.land.ground(Vector2(stance.x,stance.z))
	person.position=stance
	var target:Vector3=game.freight.global_position if working else game.truck.global_position
	if mounted:target=game.freight.global_position
	var to_target:=target-person.global_position
	person.rotation.y=lerp_angle(person.rotation.y,atan2(to_target.x,to_target.z),1.-exp(-dt*8.))
	var stepping:=smoothstep(.06,.58,absf(float(crane.velocity))) if working and crane.phase=="carry" else 0.
	var foot_cycle:=.29*sin(action_distance*4.9)*stepping+.22*sin(4.*PI*retreat)*sin(PI*retreat)
	person.get_node("LegL").rotation.x=foot_cycle
	person.get_node("LegR").rotation.x=-foot_cycle
	person.position.y+=.021*(1.-cos(action_distance*9.8))*stepping
	var approaching:float=game.pos.distance_to(game.land.road(game.END))
	var braking:=1.-smoothstep(.10,2.85,approaching)
	var is_signal:bool=game.stage in ["drive","dock","berthing"]
	if is_signal:
		var beckon:=.5+.5*sin(game.elapsed*4.0)
		right.rotation=Vector3(-1.64-.97*beckon*(1.-braking)-1.16*braking,.07,.38-.19*braking)
		var hook_target:Vector3=Vector3(crane.start.x,stance.y+.80,crane.start.z)
		var under_hook:=person.global_basis.inverse()*(hook_target-left.global_position).normalized()
		left.quaternion=Quaternion(Vector3.DOWN,under_hook)
	elif mounted or crane.phase=="mount":
		var secured:=smoothstep(2.35,3.46,float(game.port_tackle.elapsed)) if working else 1.
		right.rotation=Vector3(-.64+.42*secured,0.,.15)
		left.rotation=Vector3(-.46,0.,-.14)
	person.rotation.x=lerpf(person.rotation.x,-.10*stepping,1.-exp(-dt*5.))
	head.rotation.x=lerpf(head.rotation.x,-.19 if working and crane.phase in ["lift","carry"] else .025,1.-exp(-dt*6.))
	var handling:bool=working and crane.phase in ["lift","carry","fall","landed","recover"]
	taking=move_toward(taking,1. if handling else 0.,dt*(3.6 if handling else 2.6))
	near_hand.visible=taking>.002
	tail_hand.visible=near_hand.visible
	signal_palm.visible=is_signal
	for part in closed_parts:part.visible=not is_signal
	left.visible=not tail_hand.visible
	right.visible=not near_hand.visible
	var cut_free:=clear_deck
	if not cut_free:
		release_from=to_local(game.yoke.to_global(Vector3(0,0,.89)))
	var knot:=release_from
	var axis:=Vector3(sin(person.rotation.y),0,cos(person.rotation.y))
	var hip:=person.position+Vector3.UP*.96
	var first:=hip+axis*.34+person.basis.x*.14
	var second:=hip+axis*.17-person.basis.x*.20
	var section_direction:=(knot-first).normalized()
	if section_direction.length_squared()<.5:section_direction=Vector3.UP
	var idle_end:=knot+Vector3(.11,-1.29,.43)
	var rhythm:=sin(action_distance*3.8)
	var tension:=0.
	if handling:
		tension=smoothstep(.13,.62,float(crane.time))*(.72+.23*stepping)
		if crane.phase in ["fall","landed"]:tension*=.53
	if near_hand.visible:
		var moving:=axis*.066*rhythm*stepping+Vector3.UP*.049*rhythm*stepping
		var grasp:Vector3=first+moving if cut_free else idle_end.lerp(first+moving,taking)
		first=near_hand.reach(grasp,section_direction)
		second=tail_hand.reach(second-moving,(first-second).normalized())
	else:
		second=to_local(left.to_global(Vector3(0,-.47,.075)))
		first=second+axis*.055
	var end:=first if near_hand.visible or cut_free else idle_end
	if cut_free:knot=knot.lerp(first,1.-taking)
	var slack:=lerpf(.27,.056,tension)*(taking if cut_free else 1.)
	for i in line_sections.size():
		var lo:=float(i)/line_sections.size()
		var hi:=float(i+1)/line_sections.size()
		line_sections[i].visible=not cut_free or taking>.002
		if line_sections[i].visible:
			span(line_sections[i],knot.lerp(end,lo)+Vector3.DOWN*sin(PI*lo)*slack,knot.lerp(end,hi)+Vector3.DOWN*sin(PI*hi)*slack)
	hand_span.visible=near_hand.visible
	tail.visible=near_hand.visible
	span(hand_span,first,second)
	span(tail,second,second+Vector3(.04,-.17,-.02))
	var wrist_at:=first if near_hand.visible else to_local(right.to_global(Vector3(0,-.377,.019)))
	var lift_speed:=clampf((wrist_at.y-last_wrist_height)/maxf(dt,.001),-2.2,2.2)
	last_wrist_height=wrist_at.y
	flag_lag=lerpf(flag_lag,lift_speed,1.-exp(-dt*5.))
	cuff_flag.position=wrist_at
	cuff_flag.rotation=Vector3(.09+flag_lag*.18,person.rotation.y,.16+flag_lag*.28)
	cuff_flag.set_instance_shader_parameter("lift",flag_lag)
	cuff_flag.scale=Vector3.ONE*lerpf(1.,.65,taking)
	coil.position=second+Vector3.DOWN*.11
	coil.rotation.y=person.rotation.y
	coil.scale=Vector3.ONE*lerpf(1.,.73,tension)
