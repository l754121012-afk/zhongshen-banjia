extends SceneTree
func _initialize()->void:call_deferred("record")
func record()->void:
	var game=load("res://ringbay/Island.tscn").instantiate()
	root.add_child(game);await process_frame
	game.set_physics_process(false)
	var path:=PackedVector2Array()
	for road:Dictionary in game.land.routes:
		if road.a=="pass" and road.b=="port":
			for p:Array in road.path:path.append(Vector2(p[0],p[2]))
	game.pos=path[0];game.yaw=(path[1]-path[0]).angle()
	game.place_truck();game.camera_follow(1.);game.attach_bell();game.timer=0.
	var idx:=0;var frame:=0
	for tick in 4000:
		while idx<path.size()-1 and game.pos.distance_to(path[idx])<3.8:idx+=1
		var turn:=angle_difference(game.yaw,(path[idx]-game.pos).angle())
		game.move_vehicle(1./60.,1. if game.speed<(8. if absf(turn)<.35 else 4.) else -.2,clampf(turn*2.4,-1.,1.))
		game.camera_follow(1./60.)
		if tick%4==0:
			game.chart.queue_redraw();await process_frame;await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg(OS.get_environment("FRAMES")+"/%04d.jpg"%frame,.86);frame+=1
		if game.pos.distance_to(path[-1])<3.:
			print("ARRIVED ",frame," frames");quit();return
	quit(1)


