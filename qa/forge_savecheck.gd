extends SceneTree
var base
var job
var errors:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,text:String)->void:
	print("PASS " if ok else "FAIL ",text);if not ok:errors+=1
func boot()->void:
	base=load("res://vineyard.tscn").instantiate();root.add_child(base)
	await process_frame;await process_frame;await process_frame;job=base.dock_order
	if is_instance_valid(job):job.set_physics_process(false)
func relaunch()->void:
	if is_instance_valid(job):job.queue_free()
	base.queue_free();await process_frame;await process_frame;await boot()
func press(key:Key)->void:
	var e:=InputEventKey.new();e.keycode=key;e.physical_keycode=key;e.pressed=true;Input.parse_input_event(e);Input.flush_buffered_events()
	var release:=e.duplicate() as InputEventKey;release.pressed=false;Input.parse_input_event(release);Input.flush_buffered_events()
func advance(t:float)->void:
	for i in ceili(t*60.):job._physics_process(1./60.)
func run()->void:
	await boot();check(is_instance_valid(job) and job.stage=="opening","new player automatically enters story")
	press(KEY_E);check(job.stage=="opening","premature acceptance ignored")
	press(KEY_ESCAPE);var t:float=job.age;advance(.48);check(job.pause_panel and job.age==t,"pause freezes opening action")
	await relaunch();check(job.stage=="opening" and not job.pause_panel,"cold restart before ringing returns to prompt")
	advance(job.INVITATION_AT+.2);press(KEY_SPACE);advance(job.ACCEPT_AT+.2);press(KEY_E);check(job.stage=="yard","accepted after watching the response")
	await relaunch();advance(.10);check(job.stage=="yard" and job.first_worked and job.lift.loads[0].position.y<.5,"checkpoint in lowering resolves to landed load")
	job.pos=job.land.road(1120.);job.attach_bed();job.stage="altar";job.blessing=true;job.switch("mountain");advance(1.50)
	await relaunch();check(job.stage=="drive" and job.blessing and job.mountain_cup.visible,"repaired ceramic ear restored after crosscut")
	job.slip=job.BELL_RAIL*.82;job.speed=4.
	var click:=InputEventMouseButton.new()
	click.button_index=MOUSE_BUTTON_LEFT;click.pressed=true
	Input.parse_input_event(click);Input.flush_buffered_events()
	check(job.brace_left>0. and job.rope_grip.travel_left>0.,"real click starts bell pull")
	advance(.12)
	var distance:float=job.rope_grip.travel_left
	var pull_left:float=job.brace_left
	var offset_at_pause:float=job.slip
	press(KEY_ESCAPE)
	await relaunch()
	check(is_equal_approx(job.rope_grip.travel_left,distance) and is_equal_approx(float(job.record.get("strap_pull", -1.)),pull_left) and job.brace_left<=pull_left+.00001,"bell checkpoint preserves the unfinished pull and remaining travel")
	job.speed=0.;advance(.5)
	check(absf(job.slip-(offset_at_pause-job.Catch.grip_step(pull_left)))<.001,"restored bell completes exactly the remaining pull")
	check(job.rope_grip.travel_left>0. and "米" in job.bell_tag.detail.text,"parked bell shows remaining road distance after the pull")
	job.stage="arrival";job.learned=true;job.mount_bell();advance(15.5);check(job.stage=="ledger","arrival unlocks signed receipt")
	press(KEY_Q);check(job.stage=="invite" and base.bell_done and base.bell_padding,"invoice raises invitation and buys equipment")
	var coins:int=base.wind_wallet
	await relaunch();check(job.stage=="invite" and job.learned and job.previously_paid and base.wind_wallet==coins,"quit during invitation resumes it with no double payment")
	press(KEY_ESCAPE);press(KEY_B);await process_frame;await process_frame;job=base.dock_order
	check(not is_instance_valid(job) and base.bell_record.is_empty() and base.board.visible,"declined invitation returns to board and clears checkpoint")
	await relaunch();check(not is_instance_valid(job) and base.board.visible,"completed account reopens on board")
	base.book_select(7);job=base.dock_order;job.set_physics_process(false);advance(job.INVITATION_AT+.2);press(KEY_SPACE);advance(job.ACCEPT_AT+.2);press(KEY_E);check(job.stage=="yard","replaying the bell scene allows carrying")
	job.stage="ledger";job.learned=true;press(KEY_E);press(KEY_E);press(KEY_E);advance(.75);await process_frame;await process_frame;job=base.dock_order
	check(job!=null and job.has_method("depart_blue_quay") and base.wind_wallet==coins and base.bell_record.is_empty(),"repeat embark input changes scenes once and preserves wallet")
	job.left_dock.emit(0);await process_frame;base.queue_free();await process_frame
	print("FINISH save cases ",errors);quit(errors)

