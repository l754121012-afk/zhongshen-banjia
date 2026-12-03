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
	if snap_dir=="" or DisplayServer.get_name()=="headless":return
	await process_frame;await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png(snap_dir+"/"+name+".png")
func steer(p:Vector2,vmax:float=5.4,r:=1.7)->void:
	for j in 720:
		var v:Vector2=p-n.pos
		if v.length()<r:break
		var a:=angle_difference(n.heading,v.angle())
		key(KEY_D,a>0.04);key(KEY_A,a< -0.04)
		var cruise:=0.0 if absf(a)>1.08 else minf(vmax,1.6 if absf(a)>0.50 else vmax)
		key(KEY_W,cruise>0.0 and n.speed<cruise);key(KEY_S,n.speed>cruise+0.5)
		await frames(1)
	for k in [KEY_W,KEY_S,KEY_A,KEY_D]:key(k,false)
	check(p.distance_to(n.pos)<r,"night route "+str(p)+" actual "+str(n.pos))
func moor()->void:
	while n.speed>0.25:key(KEY_S,true);await frames(1)
	key(KEY_S,false);await frames(10);tap(KEY_E);await frames(10)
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
func road_tick()->void:
	for i in 3:base._physics_process(1./72.)
	counter+=1
	if film or counter%25==0:await process_frame
func run()->void:
	film=OS.get_cmdline_user_args().has("--film")
	base=load("res://vineyard.tscn").instantiate();root.add_child(base)
	base.set_physics_process(false)
	tap(KEY_ENTER);await process_frame;n=base.dock_order;n.set_physics_process(false)
	var intro=n.get_node_or_null("ArrivalFilm")
	if intro:tap(KEY_ESCAPE);intro._process(.7);await process_frame
	var prior:int=base.worker_runs
	var wallet:int=base.wind_wallet
	check(n.worker_aboard,"saved passenger aboard")
	for p:Vector2 in [Vector2(17,20),Vector2(11,19),Vector2(3,22),Vector2(-8,23)]:await steer(p)
	while n.speed>.25:key(KEY_S,true);await frames(1)
	key(KEY_S,false);await frames(25)
	await shot("01-at-quay")
	tap(KEY_E);await frames(30)
	await shot("02-landing")
	await frames(30);await shot("03-worker")
	await frames(72)
	check(base.worker_runs==prior+1 and base.wind_wallet==wallet+8,"one crossing pays eight")
	tap(KEY_E);await process_frame
	check(not is_instance_valid(base.dock_order) or base.dock_order.is_queued_for_deletion(),"change to daylight road")
	await process_frame
	tap(KEY_E);await road_tick()
	check(base.bread_waiting and base.freight_route==3,"same session loads bread at the day quay")
	for i in 360:
		if base.pos.x<156.:break
		var desired:=clampf((9.-base.pos.y)*.50,-.95,.95)
		var actual:=angle_difference(PI,-base.heading)
		var target_angle:=-desired
		var turn:=angle_difference(actual,target_angle)
		key(KEY_A,turn<-.02);key(KEY_D,turn>.02);key(KEY_W,base.speed<2.1)
		await road_tick()
	key(KEY_A,false);key(KEY_D,false);key(KEY_W,false)
	print("CROSS ",base.pos)
	for point in [Vector2(146,9),Vector2(136,1)]:await road_to(point)
	for x in range(130,14,-6):await road_to(Vector2(x,base.land.path_z(x)))
	await road_to(Vector2(12.,4.))
	await road_to(Vector2(7.,5.))
	for i in 35:
		if base.speed<.12:break
		key(KEY_S,true);await road_tick()
	key(KEY_S,false)
	for i in 30:await road_tick()
	await shot("04-inn")
	tap(KEY_E);await road_tick()
	check(base.inn_runs==1 and base.wind_wallet==wallet+14 and base.potter_bowl_served,"same session pays eight for passage and six for breakfast")
	for i in 170:await road_tick()
	check(base.inn_potter.plated and base.inn_potter.morsel.get_parent()==base.inn_potter.bowl,"the commuter leaves bread on the table in this same run")
	print("FINAL ERRORS ",errs)
	base.queue_free();await process_frame;await process_frame
	var until:=Time.get_ticks_msec()+650
	while Time.get_ticks_msec()<until:await process_frame
	quit(errs)





