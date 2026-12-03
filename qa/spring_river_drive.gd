extends SceneTree
var game
var option:=""
var film:=false
var pressed:Dictionary={}
var frame:=0
var pass_offset:=INF
var pass_speed:=0.
var pass_width:=0.
var pass_location:=Vector2.ZERO
var closest_frame:=0
var touched:=false
var boarded_at:=Vector3.ZERO
var nearest_water:=false
var failures:=0
var dir:=""
func _initialize()->void:call_deferred("go")
func ck(ok:bool,what:String)->void:
	print("PASS " if ok else "FAIL ",what)
	if not ok:failures+=1
func key(code:Key,on:bool)->void:
	if pressed.get(code,false)==on and Input.is_key_pressed(code)==on:return
	pressed[code]=on
	var event:=InputEventKey.new()
	event.keycode=code;event.physical_keycode=code;event.pressed=on
	Input.parse_input_event(event);Input.flush_buffered_events()
func rest()->void:
	for k in [KEY_A,KEY_D,KEY_S,KEY_W]:key(k,false)
func step()->void:
	for i in 3:game._physics_process(1./72.)
	var spring=game.spring
	if spring.step==1 and not spring.river.prints.is_empty():
		var outlet:Vector2=spring.river.prints.back()
		var offset:float=outlet.distance_to(spring.STRANDED)
		if offset<pass_offset:
			pass_offset=offset
			pass_speed=absf(game.speed)
			pass_width=spring.river.sampled_width(spring.river.odometer)
			pass_location=outlet
			closest_frame=frame
	if not touched and spring.skiff.water_under_keel(spring.river):nearest_water=true
	if spring.skiff.afloat and not touched:
		touched=true;boarded_at=spring.skiff.global_position
		print("MARK float ",frame," wet ",nearest_water," skiff ",boarded_at)
	frame+=1
	if film or frame%12==0:await process_frame
func target(to:Vector2,cap:float,limit:=210)->void:
	for i in limit:
		var dist:Vector2=to-game.pos
		if dist.length()<1.25:break
		var error:=angle_difference(-game.heading,dist.angle())
		key(KEY_A,error<-.035);key(KEY_D,error>.035)
		key(KEY_W,game.speed<cap);key(KEY_S,game.speed>cap+.2)
		await step()
	rest()
	ck(game.pos.distance_to(to)<1.5,"steer to "+str(to)+" actual "+str(game.pos))
func go()->void:
	var args:=OS.get_cmdline_user_args()
	option=args[0] if args.size() else "detour"
	film=args.has("--film")
	dir=OS.get_environment("SPRING_IMAGE")
	var profile:=OS.get_cache_dir().path_join("spring-route-%d-%d.cfg"%[OS.get_process_id(),Time.get_ticks_usec()])
	OS.set_environment("OLYMPUS_TRIAL_PROFILE",profile)
	var seed:=ConfigFile.new()
	seed.set_value("wishes","accepted",1<<6);seed.set_value("bell","done",true)
	if option!="loading":
		seed.set_value("spring","step",1);seed.set_value("spring","road_point",Vector2(146.,9.));seed.set_value("spring","road_yaw",PI)
	seed.save(profile)
	game=load("res://vineyard.tscn").instantiate();root.add_child(game);await process_frame
	game.book_select(6);await process_frame
	var opening=game.get_node_or_null("ArrivalFilm")
	if opening:
		key(KEY_ESCAPE,true);key(KEY_ESCAPE,false);opening._process(.8);await process_frame
	game.set_physics_process(false)
	if option=="loading":
		ck(game.spring.active and game.spring.step==0,"new canal commission begins at the pickup")
		key(KEY_E,true);key(KEY_E,false)
		await step()
		ck(game.spring.cart_part.visible,"taking the wheel loads its living spring")
		await target(Vector2(154.,9.),3.8)
		await target(Vector2(146.,9.),3.4)
	ck(game.spring.active and game.spring.step==1,"spring cargo route open")
	if not game.spring.active:quit(1);return
	for i in 30:await step()
	print("MARK start ",frame)
	if option=="recover":
		await target(Vector2(130.,8.5),2.7)
		ck(not touched,"driver passes the dry boat before turning back")
		key(KEY_S,true)
		for i in 180:
			await step()
			if game.pos.x>145.:break
		rest()
		ck(game.pos.x>145.,"driver backs up to approach the dry boat again")
	var speed_trial:=option in ["shore-slow","shore-fast"]
	if speed_trial:
		await target(Vector2(141.,6.2),2.6)
		var cap:=1.8 if option=="shore-slow" else 6.
		await target(Vector2(128.,6.2),cap,400)
	elif option!="straight":await target(Vector2(137.,5.3),2.6)
	else:await target(Vector2(137.,8.5),2.6)
	print("MARK pass ",frame)
	if not speed_trial:await target(Vector2(130.,9.),2.5)
	await target(Vector2(124.,15.5),2.8)
	await target(game.spring.HEAD,2.8)
	for i in 48:
		if game.speed<=.15:break
		key(KEY_S,true);await step()
	rest()
	for i in 72:await step()
	print("MARK stop ",frame," position ",game.pos)
	ck(game.bumps==0,"approach clears the rock shoulder and wheel foundation")
	ck(game.pos.distance_to(game.spring.HEAD)<game.spring.HEAD_WORK_RADIUS,"parked inside the wheel work area")
	ck(absf(game.pos.y-game.land.path_z(game.pos.x))>7.,"parked clear of the through road")
	ck(game.land.lane_distance(game.pos)<1.,"the parking bay shares the road surface and traction")
	for yaw in 12:
		ck(game.clear_for(game.spring.HEAD,yaw*TAU/12.),"full turning clearance "+str(yaw))
	ck(not game.clear_for(game.spring.WHEEL_BASE+Vector2(0,-1),0.),"wheel foundation blocks the truck")
	if not dir.is_empty() and DisplayServer.get_name()!="headless":
		await process_frame;await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(dir.path_join("canal-parking-"+option+".png"))
	var expect_rescue:=option not in ["straight","shore-fast"]
	print("MARK closest-outlet frame ",closest_frame," location ",pass_location," speed ",pass_speed," half-width ",pass_width," keel distance ",pass_offset)
	if speed_trial:
		ck(pass_width>2.0 if expect_rescue else pass_width<1.0,"measured wake widens at low speed and narrows at high speed")
		ck(pass_offset>1.8 and pass_offset<3.35,"spring outlet passes beside the gunwale")
		ck(pass_speed<2.3 if expect_rescue else pass_speed>4.6,"arrival speed at the same boat-side waypoint")
	ck(touched==expect_rescue,"only a wide enough wake floats the stranded boat")
	ck(nearest_water==expect_rescue,"visible water reaches the hull exactly on successful routes")
	if touched:ck(game.spring.skiff.global_position.distance_to(boarded_at)>2.,"boat follows the water after lifting")
	if not film:
		var was_rescued:=touched
		var money:int=game.wind_wallet
		key(KEY_E,true);key(KEY_E,false)
		for i in 52:await step()
		ck(game.spring.step==2,"can complete original wheel transfer")
		var berth:Vector2=game.spring.MOORING if was_rescued else game.spring.STRANDED
		ck(game.spring.skiff.visible and game.spring.skiff.location.distance_to(berth)<.1 and game.spring.skiff.moored==was_rescued,"rescued boat moored, bypassed boat still beached")
		ck(game.spring.skiff.fisherman.is_visible_in_tree()!=was_rescued,"rescued crew leaves the moored boat, stranded crew stays")
		ck(game.wind_wallet==money,"boat does not duplicate the original freight payout")
		game.queue_free();await process_frame;await process_frame
		game=load("res://vineyard.tscn").instantiate();root.add_child(game);await process_frame
		game.book_select(6);await process_frame
		ck(game.spring.active and game.spring.step==2 and game.spring.rescued==was_rescued,"cold reload retains wheel and boat outcome")
		ck(game.spring.skiff.fisherman.is_visible_in_tree()!=was_rescued,"cold reload restores crew at the correct stage")
		if option=="straight":
			game.queue_free();await process_frame;await process_frame
			var legacy:=ConfigFile.new()
			legacy.load(profile)
			legacy.set_value("spring","road_point",Vector2(120,9))
			legacy.set_value("spring","road_yaw",PI)
			legacy.save(profile)
			game=load("res://vineyard.tscn").instantiate();root.add_child(game);await process_frame
			game.book_select(6);await process_frame
			ck(game.spring.step==2 and game.pos.distance_to(game.spring.HEAD)<.1,"old wheel delivery save resumes parked beside the wheel")
			game.heading=-PI/2;game.speed=0.;game.chassis.reset()
			for i in 160:game.drive(1./60.,1.,0.)
			ck(game.pos.y>game.spring.HEAD.y+.5 and game.pos.y<game.spring.WHEEL_BASE.y-3. and game.clear_for(game.pos,game.heading),"throttle into the plinth stops before the wheel")
	print("FINAL ",option," errors ",failures)
	rest();game.queue_free();await process_frame;DirAccess.remove_absolute(profile)
	var drain_until:=Time.get_ticks_msec()+450
	while Time.get_ticks_msec()<drain_until:await process_frame
	quit(1 if failures else 0)


