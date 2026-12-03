extends SceneTree
# Godot --headless --main-pack <game.exe> -s <path-to-this-script>
# A separate loaded-lamp checkpoint drives the real title, helm, horn, chart and mooring inputs.

var title
var night
var errors:=0
var frame:=0
var keys:Dictionary={}
var trial_file:=""
var owns_trial:=false
var horn_frame:=-1
var reply_frame:=-1
var reward_frame:=-1
var reward_earned_frame:=-1
var inspected_pilots:=0
var saw_near_reef:=false
var saw_far_reef:=false
var reply_interrupted:=false

func _initialize()->void:
	call_deferred("run")

func check(passed:bool,description:String)->void:
	print("PASS " if passed else "FAIL ",description)
	if not passed:errors+=1

func key(code:Key,pressed:bool)->void:
	if keys.get(code,false)==pressed:return
	keys[code]=pressed
	var event:=InputEventKey.new()
	event.keycode=code
	event.physical_keycode=code
	event.pressed=pressed
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tap(code:Key)->void:
	key(code,true)
	key(code,false)

func observe()->void:
	frame+=1
	if horn_frame<0:return
	var pilots=night.pilots
	if frame==horn_frame+6:
		var before:float=pilots.wave
		tap(KEY_SPACE)
		check(pilots.wave==before and not pilots.answered,"an empty horn cannot restart the wave or ring the shore bell")
	if "双叉" in night.ferry_guide.line:
		if reply_frame<0:
			reply_frame=frame
			check(pilots.answered,"guidance starts after the shore bell answers")
	elif reply_frame>=0 and frame-reply_frame<90:
		reply_interrupted=true
	if night.found.has(true) and reward_earned_frame<0:reward_earned_frame=frame
	if "回声遗钱" in night.ferry_guide.line and reward_frame<0:reward_frame=frame
	if inspected_pilots<4:
		var i:=inspected_pilots
		var peak:float=pilots.starts[0]+.25+i*.48+.21
		if pilots.wave>=peak:
			check(pilots.brightness[i]>.94 and pilots.brightness[(i+2)%4]<.65,"the next light leads towards the quay, buoy %d"%(i+1))
			inspected_pilots+=1
	for i in night.reefs.size():
		if not night.warning_rings[i].visible:continue
		var rock:Vector3=night.reefs[i]
		var clearance:float=night.pos.distance_to(Vector2(rock.x,rock.z))-rock.y
		var strength:float=night.warning_rings[i].material_override.emission_energy_multiplier
		if clearance<2.5 and strength>1.24:saw_near_reef=true
		if clearance>7.5 and strength<.17:saw_far_reef=true

func advance(count:int)->void:
	for j in count:
		for tick in 2:night._physics_process(1./60.)
		observe()
		if frame%12==0:await process_frame

func sail_to(target:Vector2,cruise:float)->void:
	for step in 720:
		var offset:Vector2=target-night.pos
		if offset.length()<1.7:break
		var steering:=angle_difference(night.heading,offset.angle())
		key(KEY_D,steering>.04)
		key(KEY_A,steering<-.04)
		var speed:=cruise
		if absf(steering)>1.08:speed=0.
		elif absf(steering)>.5:speed=minf(1.6,cruise)
		key(KEY_W,speed>0. and night.speed<speed)
		key(KEY_S,night.speed>speed+.5)
		await advance(1)
	for code in [KEY_W,KEY_S,KEY_A,KEY_D]:key(code,false)
	check(target.distance_to(night.pos)<1.7,"reached waypoint "+str(target))

func run()->void:
	trial_file=OS.get_environment("OLYMPUS_TRIAL_PROFILE")
	if trial_file.is_empty():
		trial_file=OS.get_cache_dir().path_join("olympus-night-guide-%d-%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()])
		OS.set_environment("OLYMPUS_TRIAL_PROFILE",trial_file)
		owns_trial=true
	if FileAccess.file_exists(trial_file):
		push_error("The test requires a fresh profile and will not overwrite an existing save.")
		quit(2);return
	var seed:=ConfigFile.new()
	seed.set_value("bell","done",true)
	seed.set_value("line","blue_quay",2)
	if seed.save(trial_file)!=OK:
		push_error("Could not create the isolated lamp checkpoint.")
		quit(2);return
	AudioServer.set_bus_mute(0,true)
	title=load("res://vineyard.tscn").instantiate()
	root.add_child(title)
	await process_frame
	await process_frame
	tap(KEY_ENTER)
	await process_frame
	night=title.dock_order
	night.set_physics_process(false)
	var intro=night.get_node_or_null("ArrivalFilm")
	if intro:
		tap(KEY_ESCAPE)
		intro._process(.7)
		await process_frame
	check(night.works==2 and night.lantern_crate.visible,"loaded lamp remains on deck at the kiln")
	tap(KEY_TAB)
	await advance(1)
	check(night.chart.large and not night.ferry_guide.visible,"large chart owns the screen")
	tap(KEY_ESCAPE)
	await advance(1)
	check(not night.chart.large and night.ferry_guide.visible,"closing the chart restores the delivery")
	await sail_to(Vector2(17,20),4.4)
	horn_frame=frame
	tap(KEY_SPACE)
	check(night.pilots.wave>=0 and not night.pilots.answered,"horn emits from the boat before the reply")
	await sail_to(Vector2(12,19),3.)
	await sail_to(Vector2(7,20),3.)
	await sail_to(Vector2(3,22),3.4)
	await sail_to(Vector2(-2,23),4.)
	check(inspected_pilots==4,"all four silent signals reached the player")
	check(reply_frame>=0 and not reply_interrupted,"shore guidance has three uninterrupted seconds")
	check(reward_earned_frame>reply_frame and reward_frame>=reply_frame+90,"collected reward is reported once the guidance can be read")
	var earlier:float=night.pilots.brightness[2]
	check(night.pulse_charge>=.99,"normal rowing recharged the horn")
	tap(KEY_SPACE)
	await advance(1)
	check(night.pilots.wave>=0. and night.pilots.wave<.05 and night.pilots.brightness[2]>=earlier*.94,"recharged horn repeats without blacking out the existing lights")
	check(not night.guide_reply_pending,"repeating the horn leaves the first explanation finished")
	await sail_to(Vector2(-8,23),5.4)
	for step in 120:
		if night.speed<=.25:break
		key(KEY_S,true)
		await advance(1)
	key(KEY_S,false)
	await advance(10)
	tap(KEY_E)
	await advance(10)
	check(night.stage=="winch","muted route reaches the normal quay winch")
	check(saw_near_reef and saw_far_reef,"near hazards stay bright while distant rings recede")
	night.queue_free()
	title.queue_free()
	await process_frame
	await create_timer(.2).timeout
	if owns_trial:DirAccess.remove_absolute(trial_file)
	print("NIGHT GUIDANCE ERRORS ",errors)
	quit(0 if errors==0 else 1)
