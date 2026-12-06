extends RefCounted
## Land and water share named berths. Crossing a berth transfers control only at rest.
const PORT:=Vector2(164,-2)
const DAY:=Vector2(174,4.5)
const NIGHT:=Vector2(164,11)
const WATER:=Vector2(117,20)
const FARM:=Vector2(4,8)
const STOPS:={"港西口":PORT,"蓝棚日班":DAY,"夜渡木阶":NIGHT,"渠首":WATER,"月桂客舍":FARM}
const TITLES:={"highway":"回双弯公路","day":"进蓝棚接日班","night":"从木阶登夜船","river":"拜访守渠人","farm":"沿庄园路送货"}
var road_order:Dictionary={}
var ready_farm:=false
var restoring:=false
func install_signs(g)->void:
	var sign=preload("res://mill_road_sign.gd")
	for stop in [[Vector2(163,-5.9),"双弯公路","白帆港西口"],[Vector2(170.2,1.),"蓝棚日班","北岬船闸"],[Vector2(162,14.3),"夜渡木阶","双灯窑"]]:
		var post:Node3D=sign.new()
		g.land.add_child(post)
		post.position=g.land.surface(stop[0]);post.make(stop[1],stop[2])

var last_point:=Vector2.INF
var last_stage:=""
var last_job:=""
var save_clock:=0.

func role(g)->String:return str(g.bell_record.get("coast_role","river"))

func cargo_in_transit(g)->bool:
	return g.freight_route==3 or g.stage not in ["pickup","signed"] or is_instance_valid(g.porter)

func berth(g)->String:
	if not g.bell_record.get("canal_stop",false) or absf(g.speed)>1.55 or g.airborne or g.board.visible or g.office.visible:return ""
	if g.spring.active:
		if g.spring.testing or g.spring.transfer>0. or g.spring.ceremony>0. or g.spring.chart.visible or g.spring.reading_well or g.spring.inspection>0.:return ""
		if g.spring.step==1 or g.spring.picked:return ""
	elif cargo_in_transit(g):return ""
	if g.pos.distance_to(PORT)<4.5:return "highway"
	if g.pos.distance_to(DAY)<4.:return "day"
	if g.pos.distance_to(NIGHT)<4.2:return "night"
	if not g.spring.active and g.pos.distance_to(water_stop(g))<5.:return "river"
	if g.spring.active and g.pos.distance_to(FARM)<5.:return "farm"
	return ""

func water_stop(g)->Vector2:
	if (g.spring.step==1 or g.spring.picked) and g.spring.road_point!=Vector2.ZERO:return g.spring.road_point
	return WATER

func locate(g,where:Vector2,facing:float)->void:
	g.pos=where;g.heading=facing;g.camera_yaw=facing;g.speed=0.;g.altitude=g.land.ground(where)
	g.update_pose(1.)

func snapshot(g)->void:
	if not ready_farm or restoring or not g.bell_record.get("canal_stop",false) or role(g)!="farm" or g.spring.active or is_instance_valid(g.dock_order):return
	var part:String=g.stage
	if part in ["porter_load","loading"]:part="pickup"
	elif part in ["porter_drop","unloading","crane","rest","rejected"]:part="drive"
	if part not in ["drive","pickup","signed"]:return
	var d:Dictionary={"stage":part,"pos":g.pos,"yaw":g.heading,"receipt":g.receipt_base}
	for field in ["returning","wind_job","health","elapsed","departure","departure_heading","load_offset","reserve","rested","gate_passed","strap_paid","rail_hits","bumps","quay_tip","ledger","exit_name","delivered_at"]:
		d[field]=g.get(field)
	road_order=d
	g.bell_record["coast_delivery"]=d
	last_point=g.pos;last_stage=g.stage;last_job=str(g.returning)+str(g.wind_job)

func restore_farm(g)->void:
	restoring=true;g.board.hide();g.office.hide()
	var d:Dictionary=g.bell_record.get("coast_delivery",road_order)
	if d.get("returning",false) and not g.returning:g.begin_return()
	if d.get("wind_job",false) and not g.wind_job:g.begin_wind()
	if d.get("stage","pickup")=="drive":
		g.departure=d.get("departure",PORT);g.departure_heading=d.get("departure_heading",PI);g.retry_delivery()
	for field in ["health","elapsed","load_offset","reserve","rested","gate_passed","strap_paid","rail_hits","bumps","quay_tip","exit_name","delivered_at"]:
		if d.has(field):g.set(field,d[field])
	if d.has("ledger"):g.ledger.assign(d.ledger)
	g.stage=str(d.get("stage","pickup"))
	if g.stage=="signed":
		g.receipt_base=d.get("receipt","");g.update_shift_receipt();g.receipt.show()
		g.freight.hide()
	if g.stage=="drive":g.freight.position=Vector3(-.9+g.load_offset.x,1.1,g.load_offset.y)
	locate(g,d.get("pos",PORT),d.get("yaw",PI))
	g.update_ui();g.update_stations()
	restoring=false;ready_farm=true

func enter(g)->void:
	g.bell_record["coast_role"]="farm"
	if not road_order.is_empty():restore_farm(g)
	ready_farm=true;locate(g,PORT,PI);snapshot(g);g.file_postmarks()

func resume(g)->void:
	match role(g):
		"farm":restore_farm(g)
		"day","night":g.open_tide_dock(role(g)=="night",true,role(g)=="night")
		_:g.spring.begin()

func switch_at(g,dest:String)->void:
	var where:Vector2=g.pos
	var facing:float=g.heading
	var was_river:bool=g.spring.active
	if was_river:g.spring.leave(false)
	else:snapshot(g)
	match dest:
		"highway":g.return_to_highway()
		"river":
			g.bell_record["coast_role"]="river";g.spring.begin()
			if g.spring.active:
				locate(g,where,facing);g.spring.last_pos=where;g.spring.stamp()
		"farm":
			g.bell_record["coast_role"]="farm";ready_farm=true;locate(g,where,facing);snapshot(g);g.file_postmarks()
		"day","night":
			g.bell_record["coast_previous"]="river" if was_river else "farm"
			g.bell_record["coast_role"]=dest;g.file_postmarks();g.open_tide_dock(dest=="night",true,dest=="night")

func land_from_shift(g)->void:
	var prev:String=g.bell_record.get("coast_previous","farm")
	g.bell_record.erase("coast_previous");g.bell_record["coast_role"]=prev
	if prev=="river":g.spring.begin()
	else:restore_farm(g)
	g.file_postmarks()

func tick(g,dt:float)->void:
	if not g.bell_record.get("canal_stop",false):return
	if not g.spring.active and role(g)=="farm":
		save_clock+=dt
		if save_clock>=1.5 and (last_point.distance_to(g.pos)>6. or g.stage!=last_stage or str(g.returning)+str(g.wind_job)!=last_job):
			save_clock=0.;snapshot(g);g.file_postmarks()
	var dest:=berth(g)
	if dest!="":
		g.controls.show();g.controls.text="F　"+str(TITLES[dest])
