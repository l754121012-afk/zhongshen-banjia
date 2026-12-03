extends SceneTree

# Run with Godot --path project --headless --script ../qa/kiln_delivery.gd.
# A fresh private profile is used; normal player saves are never opened.
var game
var ferry
var profile:String
var failures:=0

func _initialize()->void:
	call_deferred("run")

func check(ok:bool,detail:String)->void:
	print("PASS " if ok else "FAIL ",detail)
	if not ok:failures+=1

func key(code:Key,down:bool)->void:
	if Input.is_physical_key_pressed(code)==down:return
	var event:=InputEventKey.new()
	event.physical_keycode=code
	event.keycode=code
	event.pressed=down
	Input.parse_input_event(event)
	Input.flush_buffered_events()

func tap(code:Key)->void:
	key(code,true)
	key(code,false)

func advance(steps:int)->void:
	for i in steps:ferry._physics_process(1./72.)

func steer(point:Vector2)->void:
	for tick in 2200:
		var delta:Vector2=point-ferry.pos
		if delta.length()<1.7:break
		var turn:=angle_difference(ferry.heading,delta.angle())
		var cruise:=0. if absf(turn)>1.08 else (1.6 if absf(turn)>.50 else 5.4)
		key(KEY_D,turn>.04)
		key(KEY_A,turn<-.04)
		key(KEY_W,cruise>0. and ferry.speed<cruise)
		key(KEY_S,ferry.speed>cruise+.5)
		advance(1)
		if tick%90==0:await process_frame
	for code in [KEY_W,KEY_S,KEY_A,KEY_D]:key(code,false)
	check(point.distance_to(ferry.pos)<1.7,"steered to %s, reached %s"%[point,ferry.pos])

func brake()->void:
	key(KEY_S,true)
	for tick in 180:
		if ferry.speed<=.25:break
		advance(1)
	key(KEY_S,false)
	advance(36)

func open_dock()->void:
	await process_frame
	ferry=game.dock_order
	ferry.set_physics_process(false)
	var intro=ferry.get_node_or_null("ArrivalFilm")
	if intro:
		tap(KEY_ESCAPE)
		intro._process(.7)
		await process_frame
	advance(108)

func load_profile(step:int)->void:
	if is_instance_valid(game):
		game.queue_free()
		await process_frame
		await create_timer(.30).timeout
	var save:=ConfigFile.new()
	save.set_value("bell","done",true)
	save.set_value("line","blue_quay",step)
	check(save.save(profile)==OK,"seeded private case at step %d"%step)
	game=load("res://vineyard.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	if step==0:
		check(game.board.continuation.visible,"fresh contextual continuation offered")
		tap(KEY_ENTER)
	else:
		game.open_tide_dock(true,false,true)
	await open_dock()

func reach_kiln(berth:Vector2)->void:
	for point:Vector2 in [Vector2(0,22),Vector2(10,20),berth]:
		await steer(point)
	brake()

func lamp_in_frame()->bool:
	var frame:Vector2=ferry.cam.get_viewport().get_visible_rect().size
	# Test the base, crown and outer handle edges, including subtitle clearance.
	for local:Vector3 in [Vector3.ZERO,Vector3.UP*1.55,Vector3(-.68,.70,0),Vector3(.68,.70,0)]:
		var point:Vector3=ferry.lantern_crate.to_global(local)
		if ferry.cam.is_position_behind(point):return false
		var uv:Vector2=ferry.cam.unproject_position(point)/frame
		if uv.x<.055 or uv.x>.945 or uv.y<.065 or uv.y>.85:return false
	return true

func check_loading()->void:
	var cash:int=game.wind_wallet
	tap(KEY_E)
	check(ferry.transfer_left>0. and ferry.lantern_crate.global_position.distance_to(ferry.pots.clay.global_position)<.001,"same lamp starts on workbench")
	check(ferry.lantern_crate.global_basis.is_equal_approx(ferry.pots.clay.global_basis),"handles retain kiln orientation at takeoff")
	for i in 8:tap(KEY_E)
	var fully_visible:=true
	var silent_ui:=true
	var first_miss:=-1
	for tick in 109:
		advance(1)
		if not lamp_in_frame():
			fully_visible=false
			if first_miss==-1:first_miss=tick
		silent_ui=silent_ui and not ferry.mail_pin.visible and not ferry.chart.visible
	check(fully_visible,"entire lamp stays in frame through landing; first miss %d"%first_miss)
	check(silent_ui,"automatic route UI waits through delivery")
	check(ferry.transfer_left<=0. and ferry.works==2 and game.wind_wallet==cash,"repeated input settles exactly one lamp")
	check(ferry.lantern_crate.position.distance_to(Vector3(-.82,.76,-.49))<.001 and ferry.lantern_crate.basis.is_equal_approx(Basis.IDENTITY),"settles in original skiff cradle and orientation")

func run()->void:
	profile=OS.get_cache_dir().path_join("kiln-delivery-%d-%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()])
	OS.set_environment("OLYMPUS_TRIAL_PROFILE",profile)
	AudioServer.set_bus_mute(0,true)
	await load_profile(0)
	await reach_kiln(Vector2(23.5,19))
	tap(KEY_E);advance(90)
	check(ferry.lamp_offer and ferry.works==0,"can consider the offered lamp")
	for point:Vector2 in [Vector2(14,21),Vector2(5,22)]:await steer(point)
	check(not ferry.lamp_offer and ferry.works==0 and ferry.pots.clay.visible and not ferry.lantern_crate.visible,"leaving the offer keeps the lamp ashore")
	for point:Vector2 in [Vector2(14,21),Vector2(23.5,19)]:await steer(point)
	brake();tap(KEY_E);advance(90)
	check_loading()
	await load_profile(1)
	check(ferry.pots.clay.visible and not ferry.lantern_crate.visible,"legacy accepted order has its lamp ashore")
	await reach_kiln(Vector2(26,21.5))
	check_loading()
	await load_profile(1)
	await reach_kiln(Vector2(26,21.5))
	tap(KEY_E);advance(9);tap(KEY_TAB);advance(2)
	check(ferry.chart.large and ferry.chart.visible,"explicit map opens during transfer")
	tap(KEY_TAB);advance(2)
	check(not ferry.chart.visible,"closing map restores clear delivery shot")
	tap(KEY_ESCAPE);await process_frame
	game.open_tide_dock(true,false,true)
	await open_dock()
	check(ferry.works==2 and ferry.lantern_crate.visible and not ferry.pots.clay.visible and ferry.lantern_crate.get_parent()==ferry.boat and ferry.transfer_left<=0.,"quit mid-transfer resumes with one lamp aboard")
	game.queue_free()
	await process_frame
	await create_timer(.85).timeout
	DirAccess.remove_absolute(profile)
	print("KILN DELIVERY ERRORS ",failures)
	quit(1 if failures else 0)