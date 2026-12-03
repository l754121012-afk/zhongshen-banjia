extends SceneTree

var game
var failures:=0
var evidence:=OS.get_environment("TRAVEL_QA_SHOTS")
var profile:=""

func _initialize()->void:call_deferred("run")

func check(ok:bool,desc:String)->void:
	print("PASS " if ok else "FAIL ",desc)
	if not ok:failures+=1

func key(code:Key,down:bool)->void:
	var event:=InputEventKey.new()
	event.keycode=code;event.physical_keycode=code;event.pressed=down
	Input.parse_input_event(event);Input.flush_buffered_events()

func tap(code:Key)->void:
	key(code,true);key(code,false)

func button(index:MouseButton,down:bool,at:Vector2)->void:
	var event:=InputEventMouseButton.new()
	event.button_index=index;event.pressed=down;event.position=at;event.global_position=at
	root.push_input(event,true)

func drag(delta:Vector2)->void:
	var event:=InputEventMouseMotion.new()
	event.button_mask=MOUSE_BUTTON_MASK_RIGHT
	event.relative=delta;event.screen_relative=delta
	Input.parse_input_event(event);Input.flush_buffered_events()

func advance(n:int)->void:
	for i in n:await physics_frame
	await process_frame

func shot(label:String)->void:
	if evidence.is_empty() or DisplayServer.get_name()=="headless":return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(evidence.path_join(label+".png"))

func run()->void:
	profile=OS.get_cache_dir().path_join("travel-qa-%d-%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()])
	OS.set_environment("OLYMPUS_TRIAL_PROFILE",profile)
	var seed:=ConfigFile.new()
	seed.set_value("bell","done",true);seed.set_value("wishes","accepted",1<<6)
	seed.set_value("spring","step",1);seed.set_value("spring","road_point",Vector2(144.,9.));seed.set_value("spring","road_yaw",PI)
	seed.save(profile)
	game=load("res://vineyard.tscn").instantiate();root.add_child(game);await process_frame
	game.book_select(6);await advance(4);tap(KEY_ESCAPE);await advance(56)
	var ui=game.travel_ui
	check(game.spring.active,"spring route accepts input")
	check(not ui.pointer.visible,"route is quiet before asking");await shot("01-drive")
	tap(KEY_T);await advance(4);await process_frame;await process_frame;check(ui.pointer.visible,"T reveals tracked target");await shot("02-locate")
	await advance(95);check(ui.pointer.visible,"guide remains readable")
	tap(KEY_T);await advance(110);check(ui.pointer.visible,"second tap renews guidance")
	await advance(159);check(not ui.pointer.visible,"temporary guide clears")
	tap(KEY_J);await advance(6);check(ui.panel.visible,"J opens events");await shot("03-events")
	var boats:Array=ui.panel.find_children("*","Button",true,false)
	var chosen:=false
	for entry:Button in boats:
		print("ROW ",entry.text)
		if entry.is_visible_in_tree() and ("船" in entry.text or "搁浅" in entry.text):
			var at:=entry.get_global_rect().get_center()
			button(MOUSE_BUTTON_LEFT,true,at);button(MOUSE_BUTTON_LEFT,false,at)
			chosen=true;break
	await advance(4)
	check(chosen and ui.tracked_id=="spring-skiff","event list selects stranded boat")
	if ui.panel.visible:tap(KEY_ESCAPE);await advance(4)
	tap(KEY_T);await advance(3);check(ui.pointer.visible and ui.tracked_id=="spring-skiff","T now guides to the boat");await shot("04-boat")
	tap(KEY_TAB);await advance(4)
	check(game.spring.chart.visible and not ui.panel.visible,"Tab still opens spring chart")
	tap(KEY_ESCAPE);await advance(25)
	var center:=root.get_visible_rect().size*.5
	var yaw:float=game.heading
	var start:Vector2=game.pos
	var original:=root.get_camera_3d().global_basis.get_rotation_quaternion()
	button(MOUSE_BUTTON_RIGHT,true,center);button(MOUSE_BUTTON_RIGHT,false,center);await advance(2)
	check(root.get_camera_3d()==game.cam,"tap without dragging keeps authored view")
	button(MOUSE_BUTTON_RIGHT,true,center);await advance(2)
	for i in 9:
		drag(Vector2(22,-4));await advance(1)
	var turn:=original.angle_to(root.get_camera_3d().global_basis.get_rotation_quaternion())
	check(turn>.20,"RMB drag changes viewpoint by %.2f rad"%turn)
	key(KEY_W,true);await advance(38);key(KEY_W,false)
	check(game.pos.distance_to(start)>.15 and absf(angle_difference(yaw,game.heading))<.05,"driving continues without steering while looking")
	await shot("05-look");await advance(160)
	button(MOUSE_BUTTON_RIGHT,false,center)
	check(Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED,"release restores pointer")
	var stopped:Vector2=game.pos
	var parked_view:=root.get_camera_3d().global_basis
	await advance(145)
	check(game.pos.distance_to(stopped)<.1 and root.get_camera_3d()!=game.cam and parked_view.is_equal_approx(root.get_camera_3d().global_basis),"parked truck keeps view after release")
	key(KEY_W,true)
	for i in 240:
		await advance(1)
		if game.pos.distance_to(stopped)>3.:break
	check(game.pos.distance_to(stopped)>3. and game.free_look.blend==1.,"first three metres preserve look direction")
	for i in 220:
		await advance(1)
		if game.free_look.blend<.85:break
	check(game.pos.distance_to(stopped)>=5.9 and game.free_look.blend>.65 and game.free_look.blend<.85,"moving six metres starts gradual return")
	var returning:=root.get_camera_3d().global_basis.get_rotation_quaternion()
	button(MOUSE_BUTTON_RIGHT,true,center);drag(Vector2(1.,0.));await advance(1)
	check(game.free_look.blend==1. and returning.angle_to(root.get_camera_3d().global_basis.get_rotation_quaternion())<.08,"new drag interrupts return continuously")
	button(MOUSE_BUTTON_RIGHT,false,center)
	await advance(220);key(KEY_W,false)
	check(root.get_camera_3d()==game.cam,"continued driving completes return")
	check(game.spring.active,"release keeps driver in spring route")
	button(MOUSE_BUTTON_RIGHT,true,center);drag(Vector2(12.,0.));await advance(2)
	tap(KEY_J);await advance(4)
	check(ui.panel.visible and root.get_camera_3d()==game.cam and Input.mouse_mode!=Input.MOUSE_MODE_CAPTURED,"event menu cancels captured view")
	button(MOUSE_BUTTON_RIGHT,false,center);tap(KEY_ESCAPE);await advance(3)
	tap(KEY_ESCAPE);await advance(4)
	var saved:=ConfigFile.new();saved.load(profile)
	check(not game.spring.active and saved.get_value("spring","step",0)==1,"leave preserves objective state")
	game.queue_free();await advance(2)
	game=load("res://vineyard.tscn").instantiate();root.add_child(game);await process_frame
	game.book_select(6);await advance(4);tap(KEY_ESCAPE);await advance(56)
	tap(KEY_T);await advance(4);await process_frame;await process_frame
	check(game.travel_ui.tracked_id=="spring-skiff" and game.travel_ui.pointer.visible,"cold continuation remembers selected event")
	game.queue_free();await advance(2);DirAccess.remove_absolute(profile)
	# Fixed-rate tests can reach quit before the audio thread releases its last mix.
	var drain_until:=Time.get_ticks_msec()+450
	while Time.get_ticks_msec()<drain_until:await process_frame
	print("TRAVEL CONTROLS ERRORS ",failures);quit(1 if failures else 0)
