extends SceneTree
func _initialize():call_deferred("probe")
func key_e():
	for on in [true,false]:
		var key:=InputEventKey.new();key.keycode=KEY_E;key.physical_keycode=KEY_E;key.pressed=on;Input.parse_input_event(key);Input.flush_buffered_events()
func probe():
	var path:=OS.get_cache_dir().path_join("relay-test-%d.cfg"%OS.get_process_id());OS.set_environment("OLYMPUS_TRIAL_PROFILE",path)
	for route in ["relay","stranded","port","inn"]:
		var cfg:=ConfigFile.new()
		cfg.set_value("wishes","accepted",1<<6);cfg.set_value("bell","done",true);cfg.set_value("spring","step",4);cfg.set_value("spring","picked",true);cfg.set_value("spring","rescued",route!="stranded");cfg.set_value("spring","road_point",Vector2(121.2,21.7));cfg.save(path)
		var g=load("res://vineyard.tscn").instantiate();root.add_child(g);await process_frame
		g.book_select(6);await process_frame
		var film=g.get_node_or_null("ArrivalFilm")
		if film:film.leaving=true;film._process(.8);await process_frame
		var s=g.spring
		if route=="port":g.pos=g.WIND_DOCK
		if route=="inn":g.pos=g.Map.LODGE
		if not g.clear_for(Vector2(121.2,21.7),PI):quit(3);return
		var value:int=g.wind_wallet
		key_e();key_e()
		var delta:int=g.wind_wallet-value
		print(route," pay ",delta," picked ",s.picked," baskets ",s.baskets)
		if (route=="relay" and (delta!=18 or s.relay_trips!=1 or s.baskets!=1 or s.picked or not s.relay_box.visible or not s.night_stock)) or (route=="inn" and delta!=11) or (route=="port" and delta!=24) or (route=="stranded" and (delta!=0 or not s.picked)):quit(4);return
		if route=="relay":
			for i in 80:s.tick(1./72.)
			if s.relay_box.position.distance_to(Vector3(-.29,.35,0))>.01:quit(5);return
			cfg.load(path)
			if cfg.get_value("spring","picked") or cfg.get_value("spring","relay_trips")!=1:quit(6);return
		g.queue_free();await process_frame;await process_frame
	DirAccess.remove_absolute(path);await create_timer(.6).timeout;quit()
