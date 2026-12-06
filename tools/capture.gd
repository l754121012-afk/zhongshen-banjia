extends SceneTree
func _initialize()->void:call_deferred("capture")
func capture()->void:
	var scene=load("res://ringbay/Island.tscn").instantiate();root.add_child(scene)
	for i in 10:await process_frame
	scene.overview=true;scene.set_plan()
	for i in 5:await process_frame
	await RenderingServer.frame_post_draw
	var folder:=OS.get_environment("ISLAND_OUT")
	root.get_texture().get_image().save_png(folder+"/全岛实机.png")
	var clips:=0;var lo:=Vector2(INF,INF);var hi:=-lo
	for p:Vector2 in scene.land.shore:
		var pixel:Vector2=scene.cam.unproject_position(scene.land.point(p))
		lo=lo.min(pixel);hi=hi.max(pixel)
		if not root.get_visible_rect().grow(-10.).has_point(pixel):clips+=1
	print("COAST_CLIPPED ",clips," silhouette ratio ",(hi.x-lo.x)/(hi.y-lo.y)," pixels ",root.get_texture().get_image().get_size())
	if (hi.x-lo.x)/(hi.y-lo.y)>1.667:clips+=1
	scene.overview=false;scene.cam.projection=Camera3D.PROJECTION_PERSPECTIVE
	scene.pos=scene.land.nodes.mill;scene.yaw=-.22;scene.place_truck();scene.camera_follow(1.)
	for i in 2:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(folder+"/磨坊路口.png")
	var views:Dictionary={"quarry":Vector3(-18,34,66),"terraces":Vector3(-27,34,60),"saltern":Vector3(-24,45,66),"mesa":Vector3(-22,29,57),"headland":Vector3(-24,25,52)}
	scene.set_physics_process(false);scene.chart.hide()
	for key:String in views:
		var p:Vector2=scene.land.nodes[key]
		if key=="saltern":p=scene.land.projected(Vector2(181,129))+Vector2(21,12)
		if key=="terraces":p+=Vector2(-24,0)
		if key=="quarry":p+=Vector2(0,-19.)
		var at:Vector3=scene.land.point(p)+Vector3.UP*3.
		scene.cam.position=at+views[key];scene.cam.look_at(at)
		for i in 3:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(folder+"/"+key+".png")
	quit(clips)
