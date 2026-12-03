extends SceneTree
var base
var n
var keys:Dictionary={}
var errs:=0
var counter:=0
var trial_file:=""
var owns_trial:=false
var snap_dir:=OS.get_environment("TIDE_QA")
func _initialize()->void:call_deferred("run")
func check(ok:bool,s:String)->void:
	print("PASS " if ok else "FAIL ",s)
	if not ok:errs+=1
func key(k:Key,on:bool)->void:
	if keys.get(k,false)==on and Input.is_physical_key_pressed(k)==on:return
	keys[k]=on
	var e:=InputEventKey.new();e.keycode=k;e.physical_keycode=k;e.pressed=on;Input.parse_input_event(e);Input.flush_buffered_events()
func tap(k:Key)->void:key(k,true);key(k,false)
func frames(count:int)->void:
	# Advance the normal physics loop with rendered frames at capture points.
	for j in count:
		for i in 3:n._physics_process(1.0/72)
		counter+=1
		if counter%25==0:await process_frame
func shot(name:String)->void:
	print("MARK ",name," ",Engine.get_frames_drawn())
	if snap_dir=="" or DisplayServer.get_name()=="headless":return
	await process_frame;await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(snap_dir+"/"+name+".png")
func run()->void:
	trial_file=OS.get_environment("OLYMPUS_TRIAL_PROFILE")
	if trial_file.is_empty() or FileAccess.file_exists(trial_file):
		trial_file=OS.get_cache_dir().path_join("lamp-install-%d-%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()])
		owns_trial=true
		OS.set_environment("OLYMPUS_TRIAL_PROFILE",trial_file)
	var profile:=ConfigFile.new()
	profile.set_value("bell","done",true)
	profile.set_value("line","blue_quay",2)
	if profile.save(trial_file)!=OK:quit(1);return
	base=load("res://vineyard.tscn").instantiate();root.add_child(base);base.set_physics_process(false)
	base.open_tide_dock(true);await process_frame;n=base.dock_order;n.set_physics_process(false)
	var intro=n.get_node_or_null("ArrivalFilm")
	if intro:tap(KEY_ESCAPE);intro._process(.7);await process_frame
	var i:=0
	for approach:Vector3 in [Vector3(-1.,-.6,0),Vector3(3.,-.4,PI),Vector3(-3.,-.8,.4),Vector3(.2,-3.,-1.)]:
		n.pos=n.BERTH+Vector2(approach.x,approach.y);n.heading=approach.z;n.view_heading=approach.z;n.speed=0;n.pose(1.,0.)
		tap(KEY_TAB);await frames(1);tap(KEY_E);await frames(1);check(n.stage=="sail" and n.chart.large,"map blocks unseen crane input")
		tap(KEY_ESCAPE);await frames(1);tap(KEY_E);await frames(32);check(n.stage=="winch","reach winch from approach "+str(i))
		if n.stage!="winch":quit(1);return
		var r=n.rig
		r.trolley=r.length*.84;r.swing=0.;r.swing_v=0.;r.velocity=0.
		await frames(28)
		var seat:Vector2=n.cam.unproject_position(r.pad)
		var lift:Vector2=n.cam.unproject_position(n.freight.global_position+Vector3.UP*.68)
		var to_right:Vector2=n.cam.unproject_position(r.pad+r.axis)
		var visible_area:=root.get_visible_rect().grow(-32.)
		check(visible_area.has_point(seat) and visible_area.has_point(lift),"lamp and receiving cradle inside camera margin")
		check(to_right.x>seat.x+10.,"D moves cargo to screen right")
		await shot("berth-%d"%i)
		r.trolley=-1.25;r.velocity=-1.25;r.swing=.1;r.swing_v=-.31;await frames(1)
		var projected:Vector3=r.sight.position-Vector3.UP*.06
		tap(KEY_SPACE)
		for j in 95:
			await frames(1)
			if r.phase=="recover":break
		check(r.phase=="recover" and r.catch_start.distance_to(projected)<.04,"prediction vs release, recovery distance "+str(r.catch_start.distance_to(projected)))
		await frames(55)
		check(n.works==2 and n.stage=="sail" and n.freight.get_parent()==n.boat,"same cargo recovered, input restored")
		i+=1
	tap(KEY_E);await frames(30)
	var r=n.rig
	r.trolley=r.length-.99;r.velocity=.54;r.swing=0.;r.swing_v=.1
	await frames(1)
	var predicted:Vector3=r.sight.position-Vector3.UP*.06
	tap(KEY_SPACE)
	for j in 96:
		await frames(1)
		if r.phase=="seated":break
	check(r.phase=="seated" and r.alignment>r.CORE and r.alignment<r.SEAT_RADIUS and r.damage==0,"cradle catches rim without phantom damage")
	check(n.freight.global_position.distance_to(predicted)<.04,"rim marker and actual contact coincide")
	await frames(210)
	check(n.works==3,"rim catch saves installed lamp")
	n.queue_free();base.queue_free();await process_frame
	if owns_trial:DirAccess.remove_absolute(trial_file)
	print("INSTALL ERRORS ",errs);quit(1 if errs else 0)