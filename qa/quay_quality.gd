extends SceneTree

var town
var night
var errors := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, message: String) -> void:
	print("PASS " if ok else "FAIL ", message)
	if not ok:
		errors += 1

func tap(key: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = key
	event.physical_keycode = key
	for pressed in [true, false]:
		event.pressed = pressed
		Input.parse_input_event(event.duplicate())
		Input.flush_buffered_events()

func scene_ready() -> void:
	await process_frame
	await process_frame
	night = town.dock_order
	var film = night.get_node_or_null("ArrivalFilm")
	if film:
		tap(KEY_ESCAPE)
		film._process(.75)
		await process_frame
	night.set_physics_process(false)

func run() -> void:
	var path := OS.get_environment("OLYMPUS_TRIAL_PROFILE")
	if path.is_empty() or FileAccess.file_exists(path):
		quit(2)
		return
	var seed := ConfigFile.new()
	seed.set_value("bell","done",true)
	seed.set_value("bell","song",true)
	seed.set_value("wishes","accepted",134)
	if seed.save(path) != OK:
		quit(2)
		return
	town = load("res://vineyard.tscn").instantiate()
	root.add_child(town)
	await process_frame
	check(town.postmark_file() == path, "separate profile")
	check(town.next_wish() == -1 and not "纸条" in town.board.detail.text, "no invitation to read an empty noticeboard")
	tap(KEY_ENTER)
	await scene_ready()
	night.pos = night.PORTS[3]
	night.port = 3
	night.speed = 0.
	night.message_left = 0.
	night.ui_update()
	check("窑工" in night.ferry_guide.tip,"without taking the optional letter the kiln still offers a conversation")
	tap(KEY_E)
	night.ui_update()
	check(night.lamp_offer and not "E" in night.ferry_guide.tip, "potter starts speaking before offering the accept key")
	tap(KEY_E)
	check(night.works == 0, "early repeat does not load the lamp")
	for i in 45:
		night._physics_process(1./60.)
	check("E" in night.ferry_guide.tip, "accept appears when the potter can pass the lamp")
	tap(KEY_E)
	check(night.works == 2 and night.lantern_crate.visible, "shown key loads the lamp")
	night.pos = night.BERTH
	night.port = -1
	night.speed = 0.
	night.transfer_left = 0.
	night.message_left = 0.
	night.ui_update()
	check("陶灯" in night.ferry_guide.heading, "loaded lamp stays the sailing objective on the family-letter route")
	tap(KEY_E)
	check(night.stage=="winch" and town.bell_letter==0, "berthing with the lamp starts unloading without taking the optional letter")
	if night.stage=="winch":
		night.rig.queue_free()
		night.stage="sail"
	night.works = 3
	night.pos = night.BERTH
	night.worker_signed = false
	tap(KEY_SPACE)
	check(night.hailed_worker and night.next_harbour()==night.PORTS[3], "worker answers the conch and the chart marks the kiln even with an unclaimed letter")
	night.pos = night.PORTS[3]
	night.port = 3
	night.transfer_left = 0.
	night.works = 3
	night.worker_signed = true
	night.message_left = 0.
	night.speed = 4.
	night.ui_update()
	check("收桨" in night.ferry_guide.tip or "慢航" in night.ferry_guide.tip, "fast approach asks for braking")
	tap(KEY_E)
	check(not night.worker_aboard, "fast approach cannot board the worker")
	night.speed = 0.
	night.message_left = 0.
	night.ui_update()
	check("窑工" in night.ferry_guide.tip, "slow approach offers the passenger")
	night.fruit_reserved = true
	night.fruit_crate.show()
	night.ui_update()
	check("果箱" in night.ferry_guide.tip, "fruit delivery prompt wins when both crew and crates are at the kiln")
	tap(KEY_E)
	check(not night.fruit_reserved and not night.worker_aboard, "displayed fruit delivery unloads the crated fruit")
	night.fruit_reserved = false
	night.message_left = 0.
	tap(KEY_E)
	check(night.worker_aboard, "boarding remains available after unloading")
	tap(KEY_TAB)
	check(night.chart.large, "chart opened")
	var instance: int = night.get_instance_id()
	tap(KEY_ESCAPE)
	await process_frame
	var same: bool = is_instance_valid(town.dock_order) and town.dock_order.get_instance_id()==instance
	check(same and not town.dock_order.chart.large, "escape closes the chart and preserves the current crossing")
	if same:
		tap(KEY_ESCAPE)
		await process_frame
	town.grain_status = 2
	town.worker_ticket = true
	town.open_board()
	check("窑工" in town.board.continuation.text, "continuation names the actual passenger before breakfast")
	town.queue_free()
	await process_frame
	for entry in [
		["lantern",2,false,false,0], ["letter",0,false,false,0],
		["worker",3,true,true,0], ["grain",3,true,false,1]
	]:
		var save := ConfigFile.new()
		save.set_value("bell","done",true)
		save.set_value("bell","song",true)
		save.set_value("line","blue_quay",entry[1])
		save.set_value("line","late_worker",entry[2])
		save.set_value("line","worker_ticket",entry[3])
		save.set_value("line","grain_status",entry[4])
		if save.save(path)!=OK:
			quit(2)
			return
		town=load("res://vineyard.tscn").instantiate()
		root.add_child(town)
		await process_frame
		tap(KEY_ENTER)
		await process_frame
		night=town.dock_order
		var intro=night.get_node_or_null("ArrivalFilm")
		check(is_instance_valid(intro) and intro.setting==entry[0],"cold continuation shows the correct opening for "+entry[0])
		night.queue_free()
		town.queue_free()
		await process_frame
	await create_timer(.25).timeout
	print("QUAY QUALITY ERRORS ",errors)
	quit(errors)
