extends RefCounted

var phase:=0.
var drive:=0.
var steer:=0.
var previous_speed:=0.
var heel:=0.
var next_ripple:=0
var ripples:Array[MeshInstance3D]=[]
var ages:Array[float]=[]
const WATER_Y:=-.56
var immersed:=[false,false]
var foley:Array[AudioStreamPlayer3D]=[]
var last_sound:=[-10.,-10.]
var clock:=0.
var conch:Node3D

func equip(rower:Node3D)->void:
	if is_instance_valid(conch):return
	conch=preload("res://ferry_conch.gd").new()
	rower.add_child(conch)


func update(job,dt:float,turn:float)->void:
	if dt<=0. or job.design.oars.size()!=2:return
	var forward:=Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP)
	var brake:=Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)
	var effort:=1. if forward or brake else 0.
	drive=move_toward(drive,effort,dt*(2.9 if effort>drive else 1.9))
	steer=lerpf(steer,turn,1.-exp(-dt*6.))
	clock+=dt
	phase=fmod(phase+dt*(3.15+minf(3.,absf(job.speed)*.30))*(maxf(drive,absf(steer)*.7)),TAU)
	var acceleration:=clampf((job.speed-previous_speed)/dt,-8.,5.)
	previous_speed=job.speed
	heel=lerpf(heel,acceleration*.0055,1.-exp(-dt*4.))
	job.boat.rotation.z+=heel
	var rower:Node3D=job.design.rower
	if job.harbor_bell:
		equip(rower)
		conch.advance(dt,job.horn.stream.get_length())
	rower.position.x=-1.80+.15*drive*cos(phase)
	rower.rotation.z=-.12+.15*drive*sin(phase)
	if is_instance_valid(conch):rower.rotation.z+=.05*conch.breath
	for i in 2:
		var side:=float(2*i-1)
		var active:=maxf(drive,absf(steer)*.72)
		var off_oar:float=conch.hand_weight if i==1 and is_instance_valid(conch) else 0.
		active*=1.-off_oar
		var pull:float=-1. if brake else 1.
		if absf(steer)>.12:pull=clampf(pull-side*steer*1.55,-1.,1.)
		var oar:Node3D=job.design.oars[i]
		oar.rotation.y=side*(.14+active*.63*sin(phase)*pull)
		oar.rotation.x=side*(-.23+active*(.52+.59*cos(phase)))
		var grip:=rower.to_local(oar.to_global(Vector3(.33,.07,-side*.44)))
		if off_oar>0.:grip=grip.lerp(rower.to_local(conch.to_global(conch.HOLD)),off_oar)
		var shoulder:=Vector3(.04,1.14,side*.27)
		var sleeve:Node3D=job.design.rower_sleeves[i]
		sleeve.position=shoulder.lerp(grip,.45)
		sleeve.quaternion=Quaternion(Vector3.UP,(grip-shoulder).normalized())
		sleeve.scale=Vector3(.25,grip.distance_to(shoulder)*1.10,.21)
		job.design.rower_hands[i].position=grip
		var tip:=oar.to_global(Vector3(-.48,-.49,1.42*side))
		var wet:bool=tip.y<WATER_Y+(.035 if immersed[i] else -.016)
		if wet!=immersed[i] and active>.24:
			if wet:leave_ripple(job,tip,oar.global_rotation.y)
			play_water(job,tip,0 if wet else 1,active)
		immersed[i]=wet
	for i in ripples.size():
		ages[i]+=dt
		var u:=ages[i]/1.55
		ripples[i].visible=u<1.
		if u>=1.:continue
		ripples[i].scale=Vector3(.43+u*.79,.2,.19+u*.48)
		ripples[i].material_override.albedo_color=Color(.68,.83,.81,.62*(1.-u)*(1.-u))

func leave_ripple(job,tip:Vector3,yaw:float)->void:
	if ripples.is_empty():
		for i in 8:
			var ring:=MeshInstance3D.new()
			var mesh:=TorusMesh.new()
			mesh.inner_radius=.91;mesh.outer_radius=1.;mesh.rings=32;mesh.ring_segments=4
			ring.mesh=mesh
			var mat:=StandardMaterial3D.new()
			mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
			mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
			ring.material_override=mat;ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			job.add_child(ring);ring.hide();ripples.append(ring);ages.append(2.)
	var ring:=ripples[next_ripple]
	ring.global_position=Vector3(tip.x,WATER_Y+.027,tip.z)
	ring.rotation.y=yaw
	ages[next_ripple]=0.
	next_ripple=(next_ripple+1)%ripples.size()

func play_water(job,tip:Vector3,event:int,strength:float)->void:
	if clock-last_sound[event]<.58:return
	last_sound[event]=clock
	if foley.is_empty():
		for clip in [preload("res://audio/ferry_oar_catch.wav"),preload("res://audio/ferry_oar_lift.wav")]:
			var player:=AudioStreamPlayer3D.new()
			player.stream=clip;player.unit_size=15.;player.max_distance=36.
			job.add_child(player);foley.append(player)
	var sound:=foley[event]
	sound.global_position=tip;sound.volume_db=lerpf(-15.,-6.5,strength)
	sound.play()
