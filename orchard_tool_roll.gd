extends RefCounted

const HOME_X:=234.5
const REACH:=2.35
enum Phase { WAIT, APPROACH, REACHING, RUN, DROPPED, CARRIED, SAFE }
var phase:=Phase.WAIT
var foot:=Vector2.ZERO
var delay:=0.
var gait:=0.
var attention:=0.
var clue:=false
var actor:Node3D
var roll:Node3D
var tester:Node3D
var wheel:Node3D
var held_wheel:=0.
var inspected:=false
var clasp:AudioStreamPlayer3D
var parked_mount:Node3D

func setup(job)->void:
	var at:Vector2=job.land.road(249.8,false,12.7)
	tester=preload("res://mill_road_sign.gd").wind_tester(job,job.art,job.land.surface(at))
	job.land.block(at,.21);wheel=tester.get_node("Head/Rotor")
	parked_mount=job.art.group(job.truck,Vector3(-2.67,1.29,.68))
	roll=make_roll(job.art,parked_mount)
	clasp=AudioStreamPlayer3D.new();roll.add_child(clasp);clasp.unit_size=5.5;clasp.max_distance=24.;clasp.volume_db=-5.
static func make_roll(art,parent:Node3D)->Node3D:
	var roll:Node3D=art.group(parent)
	var canvas=art.cyl(roll,Vector3(0,.155,0),.16,.145,.62,"#bd6940",12)
	canvas.rotation.z=PI*.5
	for x:float in [-.19,.19]:
		var strap=art.cyl(roll,Vector3(x,.155,0),.167,.167,.052,"#52453a",14)
		strap.rotation.z=PI*.5
		art.box(roll,Vector3(x,.305,.035),Vector3(.063,.025,.078),"#d9bb77")
	art.beam(roll,Vector3(.19,.13,0),Vector3(.43,.15,.035),.036,"#a6a89a")
	return roll

func sound(clip:AudioStream)->void:
	clasp.stream=clip
	clasp.play()

func home(job)->Vector2:return job.land.road(HOME_X,false,11.2)

func rear(job)->Vector2:
	var axis:=Vector2.from_angle(job.yaw)
	var target:Vector2=job.pos-axis*3.52
	target.y=maxf(target.y,job.land.center(target.x)+4.3)
	return target

func attach(parent:Node3D,at:Vector3)->void:
	if roll.get_parent()!=parent:roll.reparent(parent,false)
	roll.position=at;roll.rotation=Vector3.ZERO

func spawn(job)->void:
	actor=job.art.courier(job)
	actor.name="MillApprentice"
	actor.scale=Vector3.ONE*.92
	for part:MeshInstance3D in actor.find_children("*","MeshInstance3D",true,false):
		if part.name=="body_267A73":part.material_override=preload("res://work_cloth.gd").linen("#a95d36")
	# The pale cap identifies the mill runner from the truck as well as on foot.
	var hat=job.art.costume_parent(actor,Vector3.UP*1.6)
	job.art.cyl(hat,Vector3(0,1.68,0),.28,.22,.095,"#e2ce9e",14)
	job.art.cyl(hat,Vector3(0,1.74,-.015),.205,.165,.09,"#b29668",14)
	actor.position=job.land.surface(foot)

func snapshot()->Dictionary:
	return {"phase":phase,"foot":foot,"delay":delay,"clue":clue,"inspected":inspected}

func restore(job,data:Dictionary)->void:
	phase=clampi(int(data.get("phase",Phase.WAIT)),Phase.WAIT,Phase.SAFE) as Phase
	foot=data.get("foot",home(job))
	if foot==Vector2.ZERO:foot=home(job)
	delay=clampf(float(data.get("delay",0.)),0.,12.)
	clue=data.get("clue",false)
	inspected=data.get("inspected",false)
	if phase==Phase.CARRIED and not job.layby.outside:phase=Phase.SAFE
	if phase in [Phase.RUN,Phase.DROPPED,Phase.CARRIED]:
		spawn(job)
		if phase==Phase.RUN:attach(actor.get_node("ArmL"),Vector3(-.05,-.64,.08))
		if phase==Phase.DROPPED:attach(job,job.land.surface(home(job)))
		if phase==Phase.CARRIED:attach(job.worker.get_node("ArmL"),Vector3(-.05,-.64,.08))

func walk(job,target:Vector2,speed:float,dt:float)->bool:
	var before:=foot
	foot=foot.move_toward(target,speed*dt)
	var delta:=foot-before
	var step:=0.
	if delta.length_squared()>.000001:
		gait+=delta.length()*4.6
		step=sin(gait)
		actor.rotation.y=lerp_angle(actor.rotation.y,atan2(delta.x,delta.y),1.-exp(-dt*9.))
	actor.position=job.land.surface(foot)+Vector3.UP*(absf(step)*.029)
	actor.get_node("LegL").rotation.x=step*.53
	actor.get_node("LegR").rotation.x=-step*.53
	actor.get_node("ArmL").rotation.x=-.6 if phase==Phase.RUN else -step*.36
	actor.get_node("ArmR").rotation.x=step*.36
	return foot.distance_to(target)<.12

func take(job,next:Phase)->void:
	phase=next;delay=0.
	job.save()

func tick(job,dt:float)->void:
	if job.stage!="drive":return
	if absf(job.pos.x-HOME_X)>78.:
		if is_instance_valid(actor):actor.hide()
		return
	if not is_instance_valid(actor):
		if foot==Vector2.ZERO:foot=home(job)
		spawn(job)
	actor.show()
	held_wheel=maxf(0.,held_wheel-dt)
	wheel.rotation.z+=dt*(2.4+.8*sin(job.elapsed*1.4))*smoothstep(0.,.48,1.1-held_wheel)
	var out:bool=job.layby.outside
	var involved:=out and phase in [Phase.APPROACH,Phase.REACHING,Phase.RUN]
	attention=move_toward(attention,1. if involved else 0.,dt*(.95 if involved else .68))
	match phase:
		Phase.WAIT,Phase.SAFE:
			var circuit:=home(job)+Vector2(sin(job.elapsed*.19)*2.3,0.)
			walk(job,circuit,1.,dt)
			if phase==Phase.WAIT:
				if out and job.porter.distance_to(rear(job))>5.4:delay+=dt
				else:delay=0.
				if delay>6.:take(job,Phase.APPROACH)
		Phase.APPROACH:
			if not out:take(job,Phase.WAIT);return
			var end:=rear(job)
			# Follow the orchard edge before approaching the tailgate, clear of the parked cab.
			var target:Vector2=job.land.road(end.x,false,11.4) if absf(end.x-foot.x)>1. else end
			if walk(job,target,1.65,dt) and target==end:
				take(job,Phase.REACHING)
				sound(preload("res://audio/buckle.wav"))
				job.tell("磨坊跑腿：就借一下。松那颗螺帽，一下就好……",3.,2)
		Phase.REACHING:
			if not out:take(job,Phase.WAIT);return
			var here:Vector3=actor.global_position
			var bag:Vector3=roll.global_position
			actor.rotation.y=lerp_angle(actor.rotation.y,atan2(bag.x-here.x,bag.z-here.z),1.-exp(-dt*6.))
			actor.get_node("ArmL").rotation.x=lerpf(actor.get_node("ArmL").rotation.x,-1.16,1.-exp(-dt*4.))
			delay+=dt
			if delay>3.:
				attach(actor.get_node("ArmL"),Vector3(-.05,-.64,.08))
				sound(preload("res://audio/grab.wav"));take(job,Phase.RUN)
		Phase.RUN:
			var target:=home(job)
			if absf(foot.x-HOME_X)>1. and foot.y<job.land.center(foot.x)+9.:target=job.land.road(foot.x,false,11.)
			if walk(job,target,2.35,dt) and target==home(job):
				attach(job,job.land.surface(home(job)));take(job,Phase.DROPPED)
				if out:job.tell("磨坊跑腿：行行行，放这儿了！你自己摸摸，那扳口都磨圆了。",4.,2)
		Phase.CARRIED,Phase.DROPPED:walk(job,home(job)+Vector2(1.45,1.),1.45,dt)

func frame_subject(driver:Vector3)->Vector3:
	if attention<=0. or not is_instance_valid(actor):return driver
	return driver.lerp(actor.global_position+Vector3.UP*.94,.48*smoothstep(0.,1.,attention))

func frame_scale(driver:Vector3)->float:
	if attention<=0. or not is_instance_valid(actor):return 1.
	var separation:=driver.distance_to(actor.global_position)
	return 1.+clampf((separation-2.)*.083,0.,1.2)*smoothstep(0.,1.,attention)

func prompt(job)->String:
	if not job.layby.outside:return ""
	if phase==Phase.CARRIED and (job.porter.distance_to(rear(job))<REACH or job.porter.distance_to(job.layby.door(job))<2.25):return "E　系回工具卷"
	if phase==Phase.DROPPED and job.porter.distance_to(home(job))<REACH:return "E　捡起工具卷"
	var stand:=Vector2(tester.position.x,tester.position.z)
	if not inspected and job.porter.distance_to(stand)<1.9 and phase in [Phase.WAIT,Phase.SAFE,Phase.APPROACH]:
		return "E　试试风叶"
	if not is_instance_valid(actor) or job.porter.distance_to(foot)>REACH:return ""
	if phase in [Phase.APPROACH,Phase.REACHING]:return "E　叫住他"
	if phase==Phase.RUN:return "E　拿回工具卷"
	if not clue and phase==Phase.WAIT:return "E　问问他在找什么"
	return ""

func use(job)->bool:
	var action:=prompt(job)
	if action.is_empty():return false
	if action=="E　试试风叶":
		inspected=true;clue=true;held_wheel=1.1
		job.worker.get_node("ArmR").rotation.x=-1.1
		job.audio.play_cue("buckle");job.save()
		job.tell("铜轴有点烫手。一松手，叶子又追着风转起来。底座上烫着西风磨坊的印。",5.,2)
		return true
	if phase==Phase.CARRIED:
		attach(parked_mount,Vector3.ZERO);sound(preload("res://audio/buckle.wav"));take(job,Phase.SAFE);return true
	clue=true
	match phase:
		Phase.RUN,Phase.DROPPED:
			attach(job.worker.get_node("ArmL"),Vector3(-.05,-.64,.08));take(job,Phase.CARRIED)
			job.tell("磨坊跑腿：喏，还你。你路过那架小风车，替我瞧瞧叶子动没动？米拉还等着呢。",6.,2)
		Phase.APPROACH,Phase.REACHING:
			take(job,Phase.SAFE)
			job.tell("磨坊跑腿：手还没碰呢！磨盘转起来，我那把小扳手就老掉进糠里。" if job.mill_working else "磨坊跑腿：手还没碰呢！米拉那架风车停了一早上，我以为拧紧点就成。",5.,2)
		_:
			job.save()
			job.tell("磨坊跑腿：又响了。原先嫌吵，真安静下来，我反倒一晚上没睡好。" if job.mill_working else "磨坊跑腿：听见什么没有？往常我在这儿都嫌磨盘吵。今天从岔路一路走来，净听见自己鞋底响。",6.,2)
	return true
