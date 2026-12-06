extends RefCounted

func add(rows:Dictionary,id:String,title:String,point:Vector3)->void:
	rows[id]={"name":title,"point":point}

func sea(p:Vector2)->Vector3:
	return Vector3(p.x,.6,p.y)

func events(job)->Dictionary:
	var rows:Dictionary={}
	if not is_instance_valid(job):return rows
	if job.has_method("ear_foot") and job.stage=="drive":
		if job.layby.outside:
			add(rows,"parked_lorry","回停车带上车",job.land.surface(job.layby.door(job)))
			add_tool_event(rows,job)
			return rows
		if job.return_trip:
			add(rows,"open_port","回白帆港码头",job.land.surface(job.land.road(job.END)))
		elif job.ferry_story and not job.learned:
			if job.old_road and job.pos.x>=job.land.FAR_QUAY-6.:
				add(rows,"cape_return","沿海岬路上行，从港前路口回山路",job.land.surface(job.land.road(job.land.JOIN)))
			if job.pos.x<=job.land.FORK+70. and not job.old_road:
				add(rows,"bay_fork","下山，在双弯转入旧渡湾",job.land.surface(job.land.road(job.land.FORK+33.,true)))
			if not job.old_road and job.pos.x>job.land.FORK+70.:
				add(rows,"bay_descent","回湾坡 · 从山脊下湾",job.land.surface(job.land.bay_lane[1]))
			add(rows,"family_call","旧渡湾 · 向船主学红帆的船号",job.land.surface(job.land.road(job.land.WATCH,true,8.6)))
		elif job.ferry_story and job.learned and job.old_road and job.pos.x>=job.land.FAR_QUAY-4.:
			add(rows,"bell_port","沿灯房外的海岬路进白帆港",job.land.harbor_frame.global_position)
		elif job.ferry_story and job.learned and job.pos.x<job.coast.HORN-18.:
			add(rows,"stone_pass","沿渡湾上坡，翻过石耳山口",job.land.surface(job.land.road(job.coast.HORN)))
			add(rows,"bell_port","白帆港吊钟架",job.land.harbor_frame.global_position)
		else:add(rows,"bell_port","把回声钟送到白帆港",job.land.harbor_frame.global_position)
		if job.saw_mill_lane or job.return_trip or job.tool_roll.clue:
			add(rows,"mill_turnoff","双弯 · 西风磨坊",job.land.surface(job.land.road(431.,false,-9.)))
		if job.saw_orchard or job.return_trip:
			add(rows,"orchard_layby","双弯 · 果园停车处",job.land.surface(job.land.road(248.,false,6.)))
		add_tool_event(rows,job)
		if job.return_trip:
			add(rows,"canal_exit","港西口 · 渠首沿岸路",job.land.surface(job.land.road(job.CANAL_EXIT_X,false,3.2)))
			return rows
		if not job.packed:add(rows,"bell_camp","旧渡路 · 拜访帆匠",job.land.surface(job.land.road(job.land.CAMP,true,10.)))
		if not job.learned:add(rows,"bell_call","旧渡路 · 听渡工的船号",job.land.surface(job.land.road(job.land.WATCH,true,8.6)))
		if job.packed and not job.blessing:add(rows,"bell_shard","将陶片送回石耳",job.land.surface(job.land.road(job.coast.HORN,false,6.6)))
	elif job.get("roadside")==true and job.stage=="mill_lane":
		add(rows,"mill-yard","进院停车",job.land.surface(job.LANE_PARK))
		add(rows,"mill-road","沿石巷回双弯",job.land.surface(job.LANE_MOUTH))
	elif job.get("roadside")==true and job.stage=="visit":
		add(rows,"road_gate","回停车场上车",job.land.surface(job.ROAD_GATE))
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

func add_tool_event(rows:Dictionary,job)->void:
	var roll=job.tool_roll
	if roll.phase==roll.Phase.RUN and job.layby.outside:
		add(rows,"orchard_tools","果园 · 拿回工具卷",job.land.surface(roll.foot))
	elif roll.phase in [roll.Phase.RUN,roll.Phase.DROPPED]:
		add(rows,"orchard_tools","果园 · 找回落下的工具卷",job.land.surface(roll.home(job)))
	elif roll.phase==roll.Phase.CARRIED:
		add(rows,"orchard_tools","把工具卷系回车上",job.land.surface(roll.rear(job)))