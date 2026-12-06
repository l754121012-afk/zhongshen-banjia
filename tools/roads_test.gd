extends SceneTree
var game
var fail:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,label:String)->void:
	print("PASS " if ok else "FAIL ",label)
	if not ok:fail+=1
func drive(path:Array,reverse:bool)->bool:
	var points:=PackedVector2Array()
	for a:Array in path:points.append(Vector2(a[0],a[2]))
	if reverse:points.reverse()
	game.pos=points[0];game.yaw=(points[1]-points[0]).angle();game.speed=0.;game.chassis.reset()
	var i:=0;var idle:=0;var prior:Vector2=game.pos
	for tick in 9000:
		while i<points.size()-1 and game.pos.distance_to(points[i])<3.8:i+=1
		var goal:Vector2=points[i];var turn:=angle_difference(game.yaw,(goal-game.pos).angle())
		if game.pos.distance_to(points[-1])<3.:return true
		var target:=6.8 if absf(turn)<.35 else 3.5
		game.move_vehicle(1./60.,1. if game.speed<target else -.25,clampf(turn*2.4,-1.,1.))
		if tick%90==0:
			idle=idle+1 if prior.distance_to(game.pos)<1. else 0;prior=game.pos
			if idle>=3:
				print("Stopped at ",game.pos," next ",goal," index ",i," yaw ",game.yaw)
				return false
	return false
func run()->void:
	game=load("res://ringbay/Island.tscn").instantiate();root.add_child(game);await process_frame;game.set_physics_process(false)
	game.pos=game.land.nodes.forge;game.action();check(game.loaded,"loaded the bell")
	for r:Dictionary in game.land.routes:
		if r.grade=="open":
			var mid:Array=r.path[r.path.size()/2]
			check(game.land.distance_to_road(Vector2(mid[0],mid[2]),true)>7.,"off-road surface "+r.a+" to "+r.b)
		for rev:bool in [false,true]:check(drive(r.path,rev),"%s - %s reverse %s"%[r.a,r.b,rev])
	game.pos=game.land.nodes.quay;game.speed=0.;game.action()
	for i in 1000:game._physics_process(1./60.)
	check(game.pos.distance_to(game.land.nodes.lamp)<2. and game.loaded,"ferry lands with same bell")
	game.action();check(game.blessed,"borrow lamp")
	game.pos=game.land.nodes.port;game.speed=0.;game.action();check(game.delivered and not game.loaded,"port signs and unloads")
	for key:String in game.LOCAL:
		game.pos=game.land.nodes[key];game.speed=0.;game.action()
		check(game.consignment==key,"load local "+key)
		game.pos=game.land.nodes[game.LOCAL[key][0]];game.action()
		check(game.consignment=="" and game.stamps.has(key),"sign local "+key)
	game.pos=game.land.nodes.lamp;game.action()
	for i in 1400:game._physics_process(1./60.)
	check(game.pos.distance_to(game.land.nodes.quay)<2.,"return crossing")
	print("FAILURES ",fail);quit(fail)
