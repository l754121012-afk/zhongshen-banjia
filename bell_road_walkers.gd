extends RefCounted

const CROSS_X:=248.
const SHOULDER:=5.05
const ROUTE:=[Vector2(CROSS_X,SHOULDER),Vector2(CROSS_X,-SHOULDER),Vector2(225.,-SHOULDER),Vector2(CROSS_X,-SHOULDER),Vector2(CROSS_X,SHOULDER),Vector2(253.,8.2),Vector2(253.,12.15),Vector2(247.,14.),Vector2(253.,12.15),Vector2(253.,8.2)]
var gate:=preload("res://orchard_gate.gd").new()
var gaze:Node3D
var root:Node3D
var walker:Node3D
var runner:Node3D
var foot:=Vector2(259.,SHOULDER)
var target:=0
var pause:=0.
var crossing:=false
var run_x:=68.
var run_sign:=-1.
var walk_step:=0.
var close_call:=false
var run_step:=0.
var art:=preload("res://workshop.gd").new()

func build(job)->void:
	root=art.group(job)
	root.name="RoadsideTravellers"
	walker=art.courier(root)
	runner=art.courier(root)
	gate.build(job,root)
	gaze=walker.find_child("Gaze",true,false)
	preload("res://zephyr_people.gd").new().costume(walker,"miller")
	# The market basket gives the returning walker a recognizable silhouette in the rear-view.
	var basket:=art.group(walker.get_node("ArmL"),Vector3(-.11,-.74,.12))
	basket.scale=Vector3.ONE*.72
	var goods:=preload("res://zephyr_bakery_goods.gd").new()
	goods.weave(basket)
	var lunch:=goods.loaf(basket,Vector3(0,.09,0))
	lunch.scale=Vector3.ONE*.70
	for part:MeshInstance3D in runner.find_children("*","MeshInstance3D",true,false):
		if part.name=="body_267A73":part.material_override=preload("res://work_cloth.gd").linen("#a45e43")
		elif part.name in [&"body_A76C47",&"body_C29564"]:part.hide()
	position_actor(job,walker,foot,Vector2.LEFT,0.,false)
	position_actor(job,runner,Vector2(run_x,-SHOULDER),Vector2.LEFT,0.,true)

func snapshot()->Dictionary:
	return {"foot":foot,"target":target,"pause":pause,"crossing":crossing,"run_x":run_x,"run_sign":run_sign,"gate_opening":gate.opening}

func restore(data:Dictionary)->void:
	if data.is_empty():return
	var saved=data.get("foot")
	if typeof(saved)!=TYPE_VECTOR2 or not saved.is_finite():return
	foot=Vector2(clampf(saved.x,225.,265.),clampf(saved.y,-SHOULDER,14.))
	target=clampi(int(data.get("target",0)),0,ROUTE.size()-1)
	pause=clampf(float(data.get("pause",0.)),0.,2.65)
	crossing=bool(data.get("crossing",false)) and target in [1,4]
	run_x=clampf(float(data.get("run_x",68.)),39.,74.)
	run_sign=-1. if float(data.get("run_sign",-1.))<0. else 1.
	var job=root.get_parent()
	var dir:=foot.direction_to(ROUTE[target])
	position_actor(job,walker,foot,dir if dir!=Vector2.ZERO else Vector2.LEFT,0.,false)
	position_actor(job,runner,Vector2(run_x,-SHOULDER),Vector2(run_sign,0.),0.,true)
	gate.opening=clampf(float(data.get("gate_opening",0.)),0.,1.)
	var origin:=Vector2(gate.yard.global_position.x,gate.yard.global_position.z)
	var driver=job.record.get("porter")
	if not data.has("gate_opening") and (job.land.road(foot.x,false,foot.y).distance_to(origin)<2. or (job.record.get("on_shoulder",false) and typeof(driver)==TYPE_VECTOR2 and driver.distance_to(origin)<2.)):
		gate.opening=1.
	gate.hinge.rotation.y=smoothstep(0.,1.,gate.opening)*1.48

func crossing_occupied()->bool:
	return crossing

func safe_to_start(job)->bool:
	var distance:float=CROSS_X-job.pos.x
	var vx:float=cos(job.yaw)*job.speed
	var road_distance:float=absf(job.pos.y-job.land.center(job.pos.x))
	if road_distance<SHOULDER+1.28:
		if absf(distance)<3.85:return false
		if distance*vx>0. and absf(distance)/maxf(absf(vx),.01)<5.7:return false
	var traffic=job.get("road_traffic")
	return traffic==null or traffic.time_to_crossing(CROSS_X)>5.7

func position_actor(job,actor:Node3D,p:Vector2,dir:Vector2,phase:float,jog:bool)->void:
	var here:Vector2=job.land.road(p.x,false,p.y)
	var next:Vector2=job.land.road(p.x+dir.x*.24,false,p.y+dir.y*.24)
	var stride:=sin(phase)
	actor.position=job.land.surface(here)+Vector3.UP*(absf(stride)*(.048 if jog else .023))
	actor.rotation.y=atan2(next.x-here.x,next.y-here.y)
	actor.get_node("LegL").rotation.x=stride*(.74 if jog else .46)
	actor.get_node("LegR").rotation.x=-actor.get_node("LegL").rotation.x
	actor.get_node("ArmL").rotation.x=-.32-stride*.45 if jog else -stride*.34
	actor.get_node("ArmR").rotation.x=-.32+stride*.45 if jog else stride*.34

func tick(job,dt:float)->void:
	if not root:return
	var relevant:bool=job.pos.x<430.
	root.visible=relevant
	if not relevant:return
	run_x=clampf(run_x+run_sign*dt*2.75,39.,74.)
	if run_x<=39.:run_sign=1.
	elif run_x>=74.:run_sign=-1.
	run_step+=dt*9.25
	position_actor(job,runner,Vector2(run_x,-SHOULDER),Vector2(run_sign,0),run_step,true)
	gate.tend(walker,job.worker,job.layby.outside,dt)
	var goal:Vector2=ROUTE[target]
	var dir:=foot.direction_to(goal)
	var waiting:bool=target in [1,4] and not crossing
	if not waiting:gaze.rotation.y=lerp_angle(gaze.rotation.y,0.,1.-exp(-dt*5.))
	if pause>0.:
		pause=maxf(0.,pause-dt)
		return
	if not crossing and target in [1,4]:
		if not safe_to_start(job):
			position_actor(job,walker,foot,dir,0.,false)
			var closest:Vector2=job.pos
			var traffic=job.get("road_traffic")
			if traffic and traffic.initialized:
				var here:Vector2=job.land.road(foot.x,false,foot.y)
				for car:Vector2 in traffic.locations:
					if car.distance_squared_to(here)<closest.distance_squared_to(here):closest=car
			var sight:=walker.to_local(Vector3(closest.x,walker.global_position.y,closest.y))
			gaze.rotation.y=lerp_angle(gaze.rotation.y,clampf(atan2(sight.x,sight.z),-1.02,1.02),1.-exp(-dt*5.))
			return
		crossing=true
	var pace:=2.35 if crossing else 1.42
	var current:Vector2=job.land.road(foot.x,false,foot.y)
	if crossing and current.distance_to(job.pos)<7.:
		pace=3.5
		# Brake for the actual footprint, also when the player rolls back downhill.
		var forward:=Vector2.from_angle(job.yaw)
		var rel:Vector2=current-job.pos
		var nose:=rel.dot(forward)
		var moving_into_person:bool=(job.speed>.0 and nose>-.55) or (job.speed<.0 and nose<.55)
		if absf(nose)<3.35 and absf(rel.cross(forward))<1.52 and moving_into_person:
			if absf(job.speed)>1.9 and not close_call:
				job.shake=maxf(job.shake,.14)
				job.audio.play_cue("buckle")
				close_call=true
			job.speed=0.
			job.velocity=Vector2.ZERO
			job.chassis.velocity=Vector2.ZERO
	foot=foot.move_toward(goal,dt*pace)
	walk_step+=dt*pace*3.2
	position_actor(job,walker,foot,dir,walk_step,false)
	if target in [5,6,8,9]:
		var gate_gap:=walker.global_position.distance_to(gate.yard.global_position)
		var reach:=1.-smoothstep(.52,1.63,gate_gap)
		if reach>.01:
			walker.get_node("ArmR").rotation.x=lerpf(-sin(walk_step)*.34,-1.32,reach)
	if foot.is_equal_approx(goal):
		crossing=false
		close_call=false
		target=(target+1)%ROUTE.size()
		pause=2.65 if target==8 else (1.55 if target in [1,4] else .28)
