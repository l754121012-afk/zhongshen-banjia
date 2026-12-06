extends SceneTree
func _initialize()->void:call_deferred("capture")
func capture()->void:
	var game=load("res://ringbay/Island.tscn").instantiate()
	root.add_child(game)
	for i in 4:await process_frame
	game.set_physics_process(false)
	game.attach_bell()
	for sample:Array in [["quarry","terraces",.48,"林道"],["mill","pass",.41,"石峡"],["orchard","mill",.40,"盆地"],["mesa","headland",.49,"风蚀台地"],["headland","port",.41,"洞内"],["headland","port",.65,"出洞"],["headland","port",.90,"白帆进港"],["port","saltern",.80,"低地"],["forge","mill",.44,"草坡近道"]]:
		for road:Dictionary in game.land.routes:
			if road.a!=sample[0] or road.b!=sample[1]:continue
			var path:Array=road.path
			var idx:=int(path.size()*float(sample[2]))
			var a:Array=path[idx];var b:Array=path[idx+2]
			game.pos=Vector2(a[0],a[2]);game.yaw=Vector2(b[0]-a[0],b[2]-a[2]).angle()
			game.place_truck();game.camera_follow(1.)
			for i in 3:await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_jpg(OS.get_environment("ISLAND_OUT")+"/"+sample[3]+".jpg",.9)
	quit()


