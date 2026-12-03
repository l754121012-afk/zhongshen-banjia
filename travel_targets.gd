extends RefCounted

func add(rows:Dictionary,id:String,title:String,point:Vector3)->void:
	rows[id]={"name":title,"point":point}

func sea(p:Vector2)->Vector3:
	return Vector3(p.x,.6,p.y)

func events(job)->Dictionary:
	var rows:Dictionary={}
	if not is_instance_valid(job):return rows
	if job.has_method("ear_foot") and job.stage=="drive":
		add(rows,"bell_port","把回声钟送到白帆港",job.land.harbor_frame.global_position)
		if not job.packed:add(rows,"bell_camp","旧渡路 · 拜访帆匠",job.land.surface(job.land.road(job.land.CAMP,true,10.)))
		if not job.learned:add(rows,"bell_call","旧渡路 · 听渡工的船号",job.land.surface(job.land.road(job.land.WATCH,true,8.6)))
		if job.packed and not job.blessing:add(rows,"bell_shard","将陶片送回石耳",job.land.surface(job.land.road(job.coast.HORN,false,6.6)))
	elif job.has_method("next_harbour") and job.stage=="sail":
		if job.has_method("letter_is_current"):
			if job.worker_aboard:add(rows,"worker_home","送窑工回蓝棚",sea(job.BERTH))
			if job.grain_status==1:add(rows,"grain_quay","领粮驳进港",sea(job.BERTH))
			if job.letter_is_current():add(rows,"quay_letter","到木阶接信" if job.letter_stage==0 else "将家书送到双灯窑",sea(job.BERTH if job.letter_stage==0 else job.PORTS[3]))
			if job.works==2:add(rows,"lamp_return","将陶灯送回木阶",sea(job.BERTH))
			elif job.works==1 or (job.works==0 and job.harbor_bell):add(rows,"kiln_lamp","去双灯窑接灯",sea(job.PORTS[3]))
			if job.works==3 and not job.worker_aboard and not job.worker_signed and job.seats.size()<2 and not job.bread_loaded and not job.fruit_reserved and job.grain_status!=1 and not job.seats.any(func(id): return job.STOPS[id]==3):add(rows,"kiln_worker","接晚班窑工",sea(job.PORTS[3]))
			if job.worker_signed and job.grain_status==0 and is_instance_valid(job.lighter):add(rows,"grain_barge","外港接粮驳",sea(job.lighter.location))
			if job.fruit_reserved:add(rows,"kiln_fruit","运果到双灯窑",sea(job.PORTS[3]))
		if job.bread_loaded:add(rows,"kiln_bread","送面包到双灯窑",sea(job.PORTS[3]))
		for i:int in job.seats:add(rows,"fare_%d"%i,"送%s到%s"%[job.GUESTS[i],job.NAMES[job.STOPS[i]]],sea(job.PORTS[job.STOPS[i]]))
		if job.delivered()>=3:add(rows,"fare_close","回渡税亭收班",sea(job.PORTS[0]))
		for i in job.states.size():
			if job.states[i]==0:add(rows,"fare_%d"%i,"到%s接%s"%[job.NAMES[job.ORIGINS[i]],job.GUESTS[i]],sea(job.PORTS[job.ORIGINS[i]]))
	elif job.has_method("wind_units") and job.stage=="drive":
		var stove:bool="used_coal" in job
		add(rows,"hearth_trip" if stove else "wind_trip","把炉火送到船坞" if stove else "把风囊送到磨坊",job.land.surface(job.Terrain.MILL_PORT))
		if stove and not job.used_coal:add(rows,"hearth_coal","炭棚添炭",job.land.surface(job.COAL))
		elif not stove and not job.blessing and not job.branch_spent:add(rows,"wind_shrine","路边小祠",job.land.surface(preload("res://zephyr_coast.gd").SHRINE))
		if not job.compass_title.is_empty():add(rows,"wind_chart",job.compass_title,job.land.surface(job.compass_dest))
	elif job.has_method("cell_world"):
		match job.stage:
			"depot":
				if is_instance_valid(job.community) and job.community.carried:
					if not job.table_inn:add(rows,"quay_inn","给客舍送早餐",job.cell_world(job.community.INN))
					if not job.table_crew:add(rows,"quay_crew","给工班送早餐",job.cell_world(job.community.CREW))
				elif job.blue_focus:add(rows,"quay_pier","到木台领早饭" if job.meal_stock>0 else "蓝棚临水木台",job.cell_world(Vector2i(1,6)))
				var gate_open:bool=job.weight_cell==job.PLATE or job.gate_latched
				if not job.lens_loaded:add(rows,"lens_load","镜车吊运盘" if gate_open else "配重压盘",job.cell_world(job.DOCK if gate_open else job.PLATE))
				else:add(rows,"lens_helm","到系缆柱出发",job.cell_world(job.HELM))
			"sea":add(rows,"lens_lock","驶入升船闸",sea(job.LOCK))
			"upper":add(rows,"lens_port","抵达灯塔泊位",sea(job.BERTH))
			"hill":
				add(rows,"lens_hill","将镜片送上灯塔",job.hill.FINISH)
				if not job.hill.mark:add(rows,"hill_post","到山路邮亭盖戳",job.hill.POST)
	return rows
