extends SceneTree

var game

func _initialize()->void:call_deferred("run")

func run()->void:
	game=load("res://ringbay/Island.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.set_physics_process(false)
	game.action()
	for route:Dictionary in game.land.routes:
		if route.a!="forge" or route.b not in ["orchard","mill"]:continue
		var path:Array=route.path
		var v:Array=path[path.size()/2]
		var sample:=Vector2(v[0],v[2])
		# Opposite headings have opposite grades. Bisect to find the contour.
		var low:=0.;var high:=PI
		var sign_at_low:=signf(game.land.height(sample+Vector2.RIGHT*.5)-game.land.height(sample-Vector2.RIGHT*.5))
		for i in 24:
			var mid:float=(low+high)*.5;var axis:=Vector2.from_angle(mid)*.5
			if signf(game.land.height(sample+axis)-game.land.height(sample-axis))==sign_at_low:low=mid
			else:high=mid
		game.yaw=high;game.chassis.reset();game.speed=0.
		# Sample the same place repeatedly to isolate surface resistance from hills.
		for i in 480:
			game.pos=sample;game.move_vehicle(1./60.,1.,0.)
		var top:float=game.speed
		game.pos=sample;game.speed=4.;game.move_vehicle(1./60.,0.,0.)
		var drag:float=(4.-game.speed)*60.
		var surface:String=route.grade
		var old:=OS.get_environment("BASELINE")=="1"
		var expected_top:=13.3 if surface=="main" else (5.5 if old else 9.4)
		var expected_drag:=1.068 if surface=="main" else (1.668 if old else 1.368)
		print(surface," level cap ",top," coast decel at 4 m/s ",drag)
		if absf(top-expected_top)>.015 or absf(drag-expected_drag)>.015:quit(1);return
	quit()
