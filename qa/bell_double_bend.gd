extends SceneTree

var job
var world
var keys:Dictionary={}
var film:=false
var out_dir:=""
var frame:=0
var errors:=0
var bend:=120.
var mode:="fast"

func _initialize()->void:
	call_deferred("run")

func key(code:Key,down:bool)->void:
	if keys.get(code,false)==down and Input.is_physical_key_pressed(code)==down:return
	keys[code]=down
	var event:=InputEventKey.new()
	event.keycode=code
	event.physical_keycode=code
	event.pressed=down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func check(ok:bool,detail:String)->void:
	print("PASS " if ok else "FAIL ",detail)
	if not ok:errors+=1

func tap_strap()->void:
	for down in [true,false]:
		var event:=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=down
		Input.parse_input_event(event)
		Input.flush_buffered_events()

func tick()->void:
	for i in 3:job._physics_process(1./72.)
	frame+=1
	if film or frame%16==0:await process_frame

func run()->void:
	var args:=OS.get_cmdline_user_args()
	mode=args[0]
	bend=float(args[1])
	film=args.has("--film")
	out_dir=OS.get_environment("BELL_FILM_DIR")
	var road=load("res://bell_valley.gd").new()
	var start:=bend-37.
	var origin:Vector2=road.road(start)
	var yaw:float=(road.road(start+.1)-road.road(start-.1)).angle()
	road.free()
	var profile:=ConfigFile.new()
	var path:=out_dir.path_join("trial.cfg")
	if FileAccess.file_exists(path):DirAccess.remove_absolute(path)
	OS.set_environment("OLYMPUS_TRIAL_PROFILE",path)
	profile.set_value("bell","run",{"step":"drive","first_worked":true,"pos":origin,"yaw":yaw})
	profile.save(path)
	world=load("res://vineyard.tscn").instantiate()
	root.add_child(world)
	await process_frame
	job=world.dock_order
	job.set_physics_process(false)
	check(job.stage=="drive" and job.pos.distance_to(origin)<.1,"resume with bell on truck at road centre")
	var speed_at_apex:=0.
	var max_slip:=0.
	var worst_hp:=100.
	var farthest_from_road:=0.
	var first_warning:=-1
	var crossing:=-1
	var approach:=-1
	var triggered:=false
	var signed_peak:=0.
	var actual_availability:=-1
	var caught_at:=-1
	var pulled_from:=0.
	var first_pull_end:=0.
	var distance_since_click:=0.
	var recovered_at:=-1.
	var previous:Vector2=job.pos
	var slip_at_apex:=0.
	var hp_at_apex:=100.
	for i in 1000:
		var x:float=job.pos.x
		var aim:Vector2=job.land.road(x+4.)
		var delta:=angle_difference(job.yaw,(aim-job.pos).angle())
		key(KEY_D,delta>.018)
		key(KEY_A,delta<-.018)
		var ease:bool=mode=="slow" and x>bend-23.
		key(KEY_W,not ease or job.speed<2.7)
		await tick()
		if approach<0 and job.pos.x>=bend-(20. if bend==120. else 18.):
			approach=frame
			print("MARK art frame ",frame," x ",job.pos.x," truck ",job.pos," cam ",job.cam.global_position)
		if job.catch_left>0. and first_warning<0:first_warning=frame
		var can_pull:bool=job.rope_grip.available(job.slip/job.BELL_RAIL,job.speed,job.catch_left,job.brace_left)
		if can_pull and actual_availability<0:actual_availability=frame
		if caught_at>=0:
			distance_since_click+=job.pos.distance_to(previous)
			if frame==caught_at+3:
				var before:float=job.rope_grip.travel_left
				tap_strap()
				check(is_equal_approx(job.rope_grip.travel_left,before),"early repeated click cannot refresh the strap")
			if frame==caught_at+9:
				first_pull_end=absf(job.slip)
				check(first_pull_end+.12<pulled_from,"left click visibly pulls cargo in from the rail")
			if recovered_at<0. and job.rope_grip.travel_left<=0.:
				recovered_at=distance_since_click
				check(recovered_at>=7.9 and recovered_at<8.5,"strap recovers after driving eight metres")
		if mode=="grab" and caught_at<0 and can_pull and absf(job.slip)>.58:
			tap_strap()
			caught_at=frame
			pulled_from=absf(job.slip)
			check(job.brace_left>0. and job.rope_grip.travel_left>7.9,"left-click takes the taut strap")
		previous=job.pos
		if job.pos.x>=bend and crossing<0:
			crossing=frame
			speed_at_apex=job.speed
			slip_at_apex=job.slip
			hp_at_apex=job.hp
			print("MARK apex frame ",frame," x ",job.pos.x," speed ",speed_at_apex)
		if job.pos.x>bend-20.:
			if absf(job.slip)>max_slip:signed_peak=job.slip
			max_slip=maxf(max_slip,absf(job.slip))
			worst_hp=minf(worst_hp,job.hp)
		triggered=triggered or job.catch_hit
		farthest_from_road=maxf(farthest_from_road,job.land.road_dist(job.pos))
		if job.pos.x>=bend+28.:break

	key(KEY_W,false);key(KEY_A,false);key(KEY_D,false)
	check(crossing>=0 and job.pos.x>=bend+28.,"driver exits the bend")
	check(farthest_from_road<3.,"both runs stay in the road corridor")
	if mode=="grab":
		check(caught_at>=0 and recovered_at>0.,"driver can grab and regain the strap within this bend")
	print("GRIP frame ",actual_availability," pulled ",caught_at," offset ",pulled_from," -> ",first_pull_end," rearmed after ",recovered_at)
	print("FINAL ",mode," bend ",bend," apex ",speed_at_apex," apex-slip ",slip_at_apex," apex-hp ",hp_at_apex," peak-slip ",signed_peak," hp ",worst_hp," catch-hit ",triggered," first-warning ",first_warning," max-road-gap ",farthest_from_road," frames ",frame," errors ",errors)
	job.queue_free();world.queue_free();await process_frame;await process_frame
	DirAccess.remove_absolute(path)
	var drain_until:=Time.get_ticks_msec()+550
	while Time.get_ticks_msec()<drain_until:await process_frame
	quit(errors)





