extends SceneTree
var game
var errors:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,s:String)->void:
	print("PASS " if ok else "FAIL ",s)
	if not ok:errors+=1
func path_between(a:String,b:String)->PackedVector2Array:
	var p:=PackedVector2Array()
	for r:Dictionary in game.land.routes:
		if (a==r.a and b==r.b) or (a==r.b and b==r.a):
			for v:Array in r.path:p.append(Vector2(v[0],v[2]))
			if b==r.a:p.reverse()
			return p
	return p
func drive_leg(a:String,b:String)->bool:
	var path:=path_between(a,b);var i:=0
	for tick in 16000:
		while i<path.size()-1 and game.pos.distance_to(path[i])<4.:i+=1
		if game.pos.distance_to(path[-1])<3.5:
			for n in 150:
				if absf(game.speed)<.15:break
				game.move_vehicle(1./60.,-signf(game.speed),0.)
			return true
		var angle:=angle_difference(game.yaw,(path[i]-game.pos).angle())
		var target:=clampf(game.pos.distance_to(path[-1])*.72,2.4,7.) if absf(angle)<.4 else 3.
		var gas:=1. if game.speed<target else -.2
		if absf(angle)>2.2:gas=-1.
		game.move_vehicle(1./60.,gas,clampf(angle*2.,-1.,1.)*(-1. if game.speed<-.15 else 1.))
	print("stuck on ",a,"/",b," at ",game.pos," target ",path[i]);return false
func run()->void:
	for seq:Array in [["forge","orchard","mill","pass","port"],["forge","mill","port"],["forge","orchard","quay","lamp","market","port"]]:
		game=load("res://ringbay/Island.tscn").instantiate();root.add_child(game);await process_frame;game.set_physics_process(false)
		game.action();check(game.loaded,"load at normal spawn")
		for j in seq.size()-1:
			var a:String=seq[j];var b:String=seq[j+1]
			if a=="quay":
				game.action()
				for tick in 1500:
					if game.sail<0.:break
					game._physics_process(1./60.)
				check(game.pos.distance_to(game.land.nodes.lamp)<1. and game.loaded,"ferry carrying the truck")
				game.action()
			else:
				var ok:=drive_leg(a,b);check(ok,a+" to "+b)
				if not ok:break
		game.action();check(game.delivered,"same bell signed at port")
		game.queue_free();await process_frame
	print("JOURNEY_ERRORS ",errors);quit(errors)
