extends SceneTree
var base
var n
var keys:Dictionary={}
var errs:=0
var counter:=0
var film:=false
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
	for j in count:
		for i in 3:n._physics_process(1.0/72)
		counter+=1
		if film or counter%25==0:await process_frame
func shot(name:String)->void:
	print("MARK ",name," ",Engine.get_frames_drawn())
	if profile or snap_dir=="" or DisplayServer.get_name()=="headless":return
	await process_frame;await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(snap_dir+"/"+name+".png")
func road_to(to:Vector2)->void:
	for i in 650:
		var rel:Vector2=to-base.pos
		if rel.length()<1.4:break
		var turn:=angle_difference(-base.heading,rel.angle())
		key(KEY_A,turn<-.035);key(KEY_D,turn>.035)
		key(KEY_W,base.speed<4.5);key(KEY_S,base.speed>4.8)
		await road_tick()
	for k in [KEY_A,KEY_D,KEY_W,KEY_S]:key(k,false)
	check(base.pos.distance_to(to)<1.6,"road waypoint "+str(to)+" actual "+str(base.pos))
var profile:=false
var previous_us:=0
var times:Array[float]=[]
var frame_idx:=0
func observe()->void:
	var now:=Time.get_ticks_usec()
	if previous_us>0:times.append((now-previous_us)/1000.)
	previous_us=now
func road_tick()->void:
	frame_idx+=1
	if profile:
		for i in (2+frame_idx%2):await physics_frame
		return
	for i in 3:base._physics_process(1./72.)
	counter+=1
	if film or counter%25==0:await process_frame
func run()->void:
	base=load("res://vineyard.tscn").instantiate();root.add_child(base);await process_frame;await process_frame
	film=true
	profile=OS.get_cmdline_user_args().has("--timing")
	base.set_physics_process(profile)
	if profile:process_frame.connect(observe)
	await shot("initial")
	check(base.freight_route==3 and base.bread_waiting,"breakfast entry loaded")
	for to in [Vector2(18.,-5.),Vector2(13.,-.3),Vector2(10.,3.),Vector2(7.,5.),Vector2(5.,7.)]:
		await road_to(to)
		if to.x==13.:await shot("mid")
	for i in 35:
		if base.speed<.1:break
		key(KEY_S,true);await road_tick()
	key(KEY_S,false)
	for i in 14:await road_tick()
	await shot("breakfast")
	print("BREAKFAST UI ",base.port_caption.text," / ",base.port_caption.visible," pose ",base.pos)
	var camera_before:Transform3D=base.cam.global_transform
	var runs:int=base.inn_runs
	var wallet:int=base.wind_wallet
	for i in 4:tap(KEY_E);await road_tick()
	check(base.inn_runs==runs+1 and base.wind_wallet-wallet==6,"breakfast only pays once on repeated E")
	for i in 35:await road_tick()
	await shot("served")
	for i in 43:await road_tick()
	await shot("bread-in-bowl")
	for i in 92:await road_tick()
	await shot("bowl-table")
	if "potter_bowl_served" in base:check(base.potter_bowl_served and base.inn_potter.plated,"bowl with the meal remains on the breakfast table")
	for i in 38:await road_tick()
	await shot("return-control")
	print("AFTER UI ",base.delivery_message," wallet ",base.wind_wallet)
	if profile:
		process_frame.disconnect(observe)
		times.sort()
		print("FRAME_MS n ",times.size()," p50 ",times[times.size()/2]," p95 ",times[int(times.size()*.95)]," p99 ",times[int(times.size()*.99)]," max ",times.back()," over33 ",times.filter(func(t):return t>33.33).size())
	print("FINAL ERRORS ",errs)
	base.queue_free();await process_frame;await process_frame
	var until:=Time.get_ticks_msec()+650
	while Time.get_ticks_msec()<until:await process_frame
	quit(errs)



