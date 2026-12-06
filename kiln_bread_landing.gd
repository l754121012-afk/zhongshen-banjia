extends RefCounted

const DURATION:=2.35
var age:=-1.
var landing:Node3D
var origin:=Transform3D.IDENTITY
var worker_home:=Transform3D.IDENTITY
var ship_pose:=Transform3D.IDENTITY
var ring:Node3D

func fit(pots,basket:Node3D)->void:
	# The return shelf sits beside the lamp cradle. Both loads use the same line.
	var art=preload("res://workshop.gd").new()
	var table:=art.group(pots.tray,Vector3(.62,.59,.71))
	art.box(table,Vector3.ZERO,Vector3(1.01,.15,.98),"#976e49")
	for side:float in [-1.,1.]:
		art.beam(table,Vector3(side*.37,-.50,-.35),Vector3(side*.37,-.08,.37),.061,"#6a5541")
	landing=art.group(table,Vector3.UP*.077)
	ring=basket.get_node("LiftEye")
	worker_home=pots.potter.transform

func begin(night)->void:
	origin=night.basket.global_transform
	ship_pose=night.boat.global_transform.affine_inverse()*origin
	night.basket.reparent(night.docks[3],true)
	age=0.

func place(night)->void:
	night.basket.global_transform=landing.global_transform
	night.pots.potter.transform=worker_home
	night.pots.potter.get_node("ArmR").rotation.z=0.
	age=-1.

func tick(night,dt:float)->void:
	var line=night.pots.loading_line
	if age<0.:
		if night.bread_loaded and night.port==3 and absf(night.speed)<2.7 and night.transfer_left<=0.:
			line.line_out=move_toward(line.line_out,1.,dt*5.)
			line.rider=line.line_out
			line.draw_line()
		return
	# If another cargo already needs the running block, return it immediately.
	if night.transfer_left>0.:
		place(night)
		return
	age+=dt
	var u:=clampf(age/DURATION,0.,1.)
	var haul:=smoothstep(.17,.79,u)
	var raised:=smoothstep(.0,.21,u)*(1.-smoothstep(.77,1.,u))
	line.line_out=1.
	line.rider=1.-haul
	line.draw_line()
	var pickup:Transform3D=night.boat.global_transform*ship_pose
	var goal:=landing.global_transform
	var lift_point:=pickup.origin.lerp(origin.origin,smoothstep(.11,.27,u))
	var at:=lift_point.lerp(goal.origin,haul)+Vector3.UP*.48*raised
	var facing:=origin.basis.orthonormalized().slerp(goal.basis.orthonormalized(),haul)
	night.basket.global_transform=Transform3D(facing,at)
	var eye:=ring.global_position
	line.sling.visible=u<.98
	line.strand(line.sling,line.block.global_position,eye)
	var potter:Node3D=night.pots.potter
	var lean:=smoothstep(.32,.83,u)
	var approach:Vector3=night.pots.to_local(goal.origin)+Vector3(.72,0.,.46)-worker_home.origin
	approach.y=0.
	potter.position=worker_home.origin+approach*lean+Vector3(.34,0.,-.38)*sin(PI*lean)
	potter.rotation.y=lerp_angle(worker_home.basis.get_euler().y,atan2(-.72,-.46),lean)
	potter.rotation.x=.095*lean
	var reach:=smoothstep(.47,.89,u)*(1.-smoothstep(DURATION+.34,DURATION+1.22,age))
	var hand:=potter.get_node("ArmR") as Node3D
	hand.rotation.x=lerpf(hand.rotation.x,-1.54,reach)
	hand.rotation.z=-.16*reach
	if age>=DURATION:
		line.clear()
	if age>=DURATION+.72:
		# Ease the potter back to the wheel after he has seen the basket land.
		var back:=smoothstep(DURATION+.72,DURATION+1.50,age)
		potter.transform=potter.transform.interpolate_with(worker_home,back)
		if back>=1.:place(night)

func frame(night)->void:
	if age<0. or night.chart.large or night.stage!="sail" or absf(night.speed)>1.8:return
	var line=night.pots.loading_line
	var axis:Vector3=line.shore_eye.global_position-line.deck_eye.global_position
	axis.y=0.
	var side:=axis.normalized().cross(Vector3.UP)
	if side.dot(night.docks[3].global_basis.z)<0.:side=-side
	var lens:Vector3=(side*.28-night.docks[3].global_basis.x*.92).normalized()*(4.7+.10*axis.length())+Vector3.UP*2.0
	var subject:Vector3=night.basket.global_position+Vector3.UP*.61
	subject=subject.lerp(night.pots.potter.global_position+Vector3.UP*1.04,.39*smoothstep(.75,1.85,age))
	var shot:=Transform3D(Basis.looking_at(-lens,Vector3.UP),subject+lens)
	var amount:=smoothstep(.0,.52,age)*(1.-smoothstep(2.47,3.5,age))
	night.cam.global_transform=night.cam.global_transform.interpolate_with(shot,amount)
