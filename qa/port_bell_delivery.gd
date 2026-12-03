extends SceneTree

var town
var job
var errors := 0
var path := OS.get_environment("OLYMPUS_TRIAL_PROFILE")
var keys := {}

func _initialize() -> void:
	call_deferred("run")

func check(ok:bool, detail:String) -> void:
	print("PASS " if ok else "FAIL ",detail)
	if not ok:errors+=1

func key(code:Key, down:bool) -> void:
	if keys.get(code,false)==down:return
	keys[code]=down
	var event:=InputEventKey.new()
	event.keycode=code;event.physical_keycode=code;event.pressed=down
	Input.parse_input_event(event);Input.flush_buffered_events()

func tap(code:Key) -> void:
	key(code,true);key(code,false)

func boot() -> void:
	town=load("res://vineyard.tscn").instantiate()
	root.add_child(town)
	for i in 3:await process_frame
	job=town.dock_order
	job.set_physics_process(false)

func close_game() -> void:
	job.queue_free();town.queue_free()
	await process_frame;await process_frame

func step(count:int=1) -> void:
	for i in count:job._physics_process(1./60.)

func unload(offset:float) -> void:
	tap(KEY_E)
	check(job.stage=="crane","E starts a suspended load")
	if job.stage!="crane":return
	var rig=job.rig
	rig.rng.seed=3269;rig.gust_wait=2.3;rig.gust_duration=1.;rig.gust_force=5.1
	step(48)
	for i in 1500:
		var remaining:float=rig.length+offset-rig.trolley
		key(KEY_D,remaining>maxf(.09,rig.velocity*absf(rig.velocity)/16.+.09))
		key(KEY_A,remaining<minf(-.09,rig.velocity*absf(rig.velocity)/16.-.09))
		var x:float=rig.trolley+rig.swing+(rig.velocity+rig.swing_v)*sqrt(2.*rig.height/9.8)
		if absf(x-rig.length-offset)<.12 and absf(rig.velocity)<.55:break
		step()
	key(KEY_A,false);key(KEY_D,false);tap(KEY_SPACE)
	step(90)

func run() -> void:
	if path.is_empty() or FileAccess.file_exists(path):
		quit(2);return
	var profile:=ConfigFile.new()
	profile.set_value("bell","run",{"step":"dock","first_worked":true,"pos":Vector2(1584.,0.),"hp":98.})
	profile.save(path)
	await boot()
	var station:=job.port_crane as Node3D
	check(station.is_visible_in_tree() and job.rig==null,"the crane is already standing when the truck arrives")
	var wallet:int=town.wind_wallet
	tap(KEY_E);step(48);tap(KEY_SPACE)
	for i in 75:
		if job.rig.phase=="landed":break
		step()
	var expected_loss:float=job.port_impact_loss()
	job.update_hud()
	check(is_equal_approx(job.freight.global_position.y,job.rig.start.y),"early release lands on the physical truck bed")
	check(("−%.1f"%expected_loss) in job.controls.text,"impact notice quotes the actual cargo loss")
	for i in 50:
		if job.rig.phase=="recover":break
		step()
	check(job.stage=="crane" and job.rig.phase=="recover","early release enters recovery")
	var after_miss:float=job.hp
	check(is_equal_approx(98.-after_miss,expected_loss),"one damage formula drives the notice and settlement")
	var grounded:Vector3=job.freight.global_position
	step(40)
	check(job.freight.global_position.y>grounded.y+.25,"hook lifts the missed load from where it landed")
	tap(KEY_ESCAPE)
	var held:Vector3=job.freight.global_position
	step(90)
	check(job.freight.global_position.is_equal_approx(held),"pause holds recovery in place")
	tap(KEY_ESCAPE);step(160)
	check(station.is_visible_in_tree() and job.port_crane==station,"the dock keeps the same crane after a missed drop")
	check(job.stage=="dock" and job.freight.get_parent()==job.truck,"recovered load rests in truck bed")
	check(is_equal_approx(job.hp,after_miss) and town.wind_wallet==wallet,"recovery has a single damage charge and no payment")
	unload(.85)
	check(job.stage=="crane" and job.rig.phase=="mount","a near miss mounts from its real offset")
	if job.stage!="crane" or job.rig.phase!="mount":quit(1);return
	var at_pad:Vector3=job.freight.global_position
	var integrity:float=job.hp
	step(75)
	check(job.freight.global_position.y>at_pad.y+.25,"bell leaves the pad before reaching the frame")
	tap(KEY_E);tap(KEY_SPACE)
	check(job.stage=="crane","interaction cannot ring an unsecured bell")
	tap(KEY_TAB)
	held=job.freight.global_position;step(120)
	check(job.freight.global_position.is_equal_approx(held),"waybill freezes installation")
	tap(KEY_TAB);tap(KEY_ESCAPE)
	await close_game();await boot();step(2)
	check(job.stage=="ring" and job.freight.get_parent()==job.land.harbor_frame,"cold restart resumes at secured bell")
	check(is_equal_approx(job.hp,integrity) and town.wind_wallet==wallet,"restart keeps landing damage and unpaid fare")
	check(job.port_tackle.visible and job.port_tackle.bell_pull.visible and job.guide.visible,"restored bell has pull line and in-world interaction")
	tap(KEY_E);step(173)
	check(job.stage=="arrival" and job.reply.stream==job.tracks[3],"direct route answers with the pilot's horn")
	step(345)
	check(job.pilot_berth.loop.position.distance_to(job.pilot_berth.POST)<.1,"returned boat has cast the loop on the actual bollard")
	check(job.land.architecture.sail.scale.y<.2,"the pilot takes in the sail before final settlement")
	step(415)
	check(job.stage=="ledger","wait for the ship before taking payment")
	tap(KEY_E)
	check(town.wind_wallet==wallet+job.fare(integrity,false),"payment matches integrity after a retry")
	await close_game()
	var damaged:=ConfigFile.new()
	damaged.set_value("bell","run",{"step":"dock","first_worked":true,"pos":Vector2(1584.,0.),"hp":34.,"song":true})
	damaged.save(path)
	await boot()
	tap(KEY_E);step(48);tap(KEY_SPACE);step(330)
	check(job.stage=="dock" and job.hp<30.,"missed landing returns damaged bell to dock")
	check("铆" in job.phrase,"damaged bell gets repair instructions even when it missed the pad")
	tap(KEY_E);step(2)
	check(job.stage=="dock" and is_equal_approx(job.hp,43.) and job.rigging_repaired,"repair restores lifting eligibility")
	unload(0.)
	step(260)
	check(job.stage=="ring","a repaired bell can be hung")
	tap(KEY_E);step(174)
	check(job.stage=="arrival" and job.reply.stream==job.tracks[2],"ship answers the family signal")
	step(760)
	var owed:int=job.fare(job.hp,true,true)
	wallet=town.wind_wallet
	tap(KEY_E)
	check(town.wind_wallet==wallet+owed,"repaired fare includes the four-coin deduction once")
	await close_game()
	print("PORT DELIVERY ERRORS ",errors);quit(errors)
