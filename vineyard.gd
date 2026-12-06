extends Node3D

const Map=preload("res://vineyard_land.gd")
const Art=preload("res://workshop.gd")
var land:=Map.new()
var art:=Art.new()
var wear:=preload("res://cargo_wear.gd").new()
var audio=preload("res://sound.gd").new()
var truck:Node3D
var freight:Node3D
var receiver:Node3D
var cam:=Camera3D.new()
var pos:=Vector2(1.0,2.0)
var heading:=0.0
var chassis:=preload("res://road_chassis.gd").new()
var wheel_traces:=preload("res://zephyr_wheels.gd").new()
var lodge_light:=preload("res://lodge_road_light.gd").new()
var speed:=0.0
var pitch:=0.0
var roll:=0.0
var altitude:=0.0
var vy:=0.0
var airborne:=false
var reserve:=1
var wind_used:=false
var lean:=0.0
var lean_v:=0.0
# Deck coordinates are longitudinal (x) and lateral (y); neither has a centering spring.
const RAIL:=Vector2(0.37,0.56)
var load_offset:=Vector2.ZERO
var load_velocity:=Vector2.ZERO
const Catch:=preload("res://cargo_catch.gd")
var rope_grip:=Catch.new()
const BRACE_DISTANCE:=Catch.PULL
const BRACE_DURATION:=Catch.DURATION
const CATCH_WINDOW:=Catch.WINDOW
var brace_time:=0.0
var slip_caught:=false
var slip_side:=0
var catch_left:=0.0
var calm_time:=0.0
var pending_hit:=0.0
var catch_strap:Node3D
var buckle:Node3D
var brace_travel:=0.0
var impact_time:=0.0
var rail_loss:=0
var last_warning:=""
var rail_hits:=0
var health:=100.0
var departure:=Vector2.ZERO
var departure_heading:=0.0
var landing_note:=""
var stage:="pickup"
var handoff:=0.0
var duration:=1.0
var carry_from:=Vector3.ZERO
var carry_to:=Vector3.ZERO
var exit_name:=""
const REACH:=5.4
var stations:Array[Dictionary]=[]
var clock:=0.0
var was_ready:=false
var delivered_at:=Vector2.ZERO
var view_blend:=1.0
var walked:=0.0
var title:=Label.new()
var road_paper:=StyleBoxFlat.new()
var receipt_on_paper:=false
var caption_style:StyleBox
var ordinary_title:StyleBox
var lodge_header:=false
var breakfast_daylight:=false
var info:=Label.new()
var controls:=Label.new()
var traffic:=preload("res://cape_traffic.gd").new()
var crane:Node3D
var quay_tip:=0
var porter:Node3D
var wind_job:=false
var strap_paid:=false
var gate_passed:=false
var porter_time:=0.0
var dock_gate:Node3D
const WIND_SOURCE:=Vector2(3,9)
const WIND_DOCK:=Vector2(167,12)
var returning:=false
var rested:=false
var rest_time:=0.0
var ledger:Array[int]=[]
var tag=preload("res://freight_tag.gd").new()
var receipt:=Label.new()
var dock_order:Node3D
var dock_earnings:=0
var night_earnings:=0
var bell_record:Dictionary={}
var orchard_tools:Dictionary={}
var mill_vane_read:=false
var mountain_wind_order:Dictionary={}
var family_bay:=true
var bell_done:=false
var bell_padding:=false
var bell_song:=false
var bell_selected:=false
var bell_blessed:=false
var bell_letter:=0
var zephyr_selected:=false
var wind_wallet:=0
var wind_level:=0
var wind_receipt:=""
var wind_last_charge:=0
var wind_runs:=0
var wind_bell:=false
var lamp_supper_bonus:=0
var quay_mirror:=false
var worker_runs:=0
var worker_ticket:=false
var lamp_worker_home:=false
var lamp_step:=0
var grain_status:=0
var spring:=preload("res://spring_line.gd").new()
var grain_pay:=0
var meal_stock:=0
var table_inn:=false
var table_crew:=false
var inn_regular_pay:=0
var grain_position:=Vector2.ZERO
var grain_helm:=Vector2.ZERO
var grain_heading:=0.
var barge_heading:=0.
var barge_velocity:=Vector2.ZERO
var grain_bumps:=0
var road_quay:Node3D
var hearth_moved:=false
var freight_route:=0
var bread_checkpoint:=Vector2.ZERO
var bread_heading:=PI
var market_open:=false
var market_bonus:=0
var laurel_carried:=false
var last_breakfast_laurel:=false
var laurel_income:=0
var resume_signed_after_bread:=false
var delivery_message:=""
var delivery_time:=0.
var bread_sites:Array[Node3D]=[]
var inn_runs:=0
var move_pay:=0
var hot_pay:=0
var office:=preload("res://freight_office.gd").new()
var bread_case:Node3D
var fallback_table:Node3D
var inn_table:Node3D
var inn_potter:Node3D
var potter_bowl_served:=false
var bread_waiting:=false
var bread_shipments:=0
var port_return:=preload("res://zephyr_port.gd").new()
var port_view:=0.
var port_talk:=0.
var port_caption:=Label.new()
var night_selected:=false
var day_best:=0
var night_best:=0
var north_beacon:=false
var diver_lamp:=false
var known_jobs:int=1<<7
var wine_delivered:=false
var return_to_wishes:=false
var quay_welcome:=""
var board:=preload("res://harbour_board.gd").new()
var book_button:=Button.new()
var day_button:=Button.new()
var night_button:=Button.new()
var receipt_base:=""
var camera_yaw:=0.0
var shot_mode:="road"
var shot_from:=Transform3D.IDENTITY
var shot_blend:=1.0
var hook_focus:=Vector3.ZERO
var bumps:=0
var elapsed:=0.0

var travel_ui:=preload("res://travel_ui.gd").new()
var free_look:=preload("res://free_look.gd").new()
var profile_path:=""

func postmark_file()->String:
	if profile_path.is_empty():
		profile_path=OS.get_environment("OLYMPUS_TRIAL_PROFILE")
		if profile_path.is_empty() and OS.has_feature("foundry_guidance"):
			var folder:=OS.get_executable_path().get_base_dir().path_join("存档")
			if DirAccess.make_dir_recursive_absolute(folder)==OK:
				profile_path=folder.path_join("铸钟山.cfg")
			else:profile_path="user://foundry-guidance.cfg"
		if profile_path.is_empty():profile_path="user://harbour_postmarks.cfg"
	return profile_path

func read_postmarks()->void:
	var profile:=ConfigFile.new()
	if profile.load(postmark_file())!=OK:return
	bell_blessed=profile.get_value("bell","blessed",false);bell_letter=clampi(profile.get_value("bell","letter",0),0,2)
	mill_vane_read=profile.get_value("orchard","mill_vane_read",false)
	orchard_tools=profile.get_value("orchard","tools",{})
	bell_record=profile.get_value("bell","run",{});bell_done=profile.get_value("bell","done",false);bell_padding=profile.get_value("bell","padding",false);bell_song=profile.get_value("bell","song",false)
	family_bay=bool(profile.get_value("bell","family_bay",bell_record.get("ferry_story",false)))
	var saved_wind=profile.get_value("westwind","mountain_order",{})
	if saved_wind is Dictionary:mountain_wind_order=saved_wind
	var tracking=profile.get_value("travel","tracked",{})
	if tracking is Dictionary:travel_ui.selection=tracking
	spring.load_state(profile)
	coast.road_order=profile.get_value("coast","road_order",{})
	day_best=maxi(0,int(profile.get_value("port","day_best",0)));night_best=maxi(0,int(profile.get_value("port","night_best",0)))
	north_beacon=bool(profile.get_value("port","north_beacon",false));diver_lamp=bool(profile.get_value("port","diver_lamp",false))

	wind_wallet=maxi(0,int(profile.get_value("westwind","wallet",day_best+night_best)))
	wind_level=clampi(int(profile.get_value("westwind","level",0)),0,2)
	wind_receipt=str(profile.get_value("westwind","receipt",""))
	bread_waiting=bool(profile.get_value("westwind","bread_waiting",wind_level==2))
	bread_shipments=int(profile.get_value("westwind","bread_shipments",0))
	lamp_supper_bonus=int(profile.get_value("line","supper_income",0))
	lamp_worker_home=bool(profile.get_value("line","late_worker",false))
	grain_status=clampi(int(profile.get_value("line","grain_status",0)),0,2)
	meal_stock=clampi(int(profile.get_value("line","meal_stock",1 if grain_status==2 else 0)),0,2)
	table_inn=bool(profile.get_value("line","table_inn",false))
	table_crew=bool(profile.get_value("line","table_crew",false))
	inn_regular_pay=int(profile.get_value("line","inn_regular_pay",0))
	grain_pay=int(profile.get_value("line","grain_pay",0))
	grain_position=profile.get_value("line","grain_position",Vector2(7,-19))
	grain_helm=profile.get_value("line","grain_helm",Vector2(6,-15))
	grain_heading=float(profile.get_value("line","grain_heading",0))
	barge_heading=float(profile.get_value("line","barge_heading",grain_heading))
	barge_velocity=profile.get_value("line","barge_velocity",Vector2.ZERO)
	grain_bumps=clampi(int(profile.get_value("line","grain_bumps",0)),0,3)
	quay_mirror=bool(profile.get_value("line","quay_mirror",false)) and lamp_worker_home
	worker_runs=maxi(1 if lamp_worker_home else 0,int(profile.get_value("line","worker_runs",0)))
	worker_ticket=bool(profile.get_value("line","worker_ticket",false))
	lamp_step=clampi(int(profile.get_value("line","blue_quay",0)),0,3)
	hearth_moved=bool(profile.get_value("line","hearth_moved",false))
	freight_route=clampi(int(profile.get_value("line","freight_route",2 if bread_waiting else 0)),0,3)
	bread_checkpoint=profile.get_value("line","road_position",WIND_DOCK-Vector2(2.5,0))
	bread_heading=float(profile.get_value("line","road_heading",PI))
	last_breakfast_laurel=bool(profile.get_value("line","last_breakfast_laurel",false))
	laurel_carried=bool(profile.get_value("line","laurel_carried",false)) and freight_route==3
	laurel_income=int(profile.get_value("line","laurel_income",0))
	market_open=bool(profile.get_value("line","market_open",false))
	market_bonus=int(profile.get_value("line","market_bonus",0))
	inn_runs=int(profile.get_value("line","inn_runs",0))
	potter_bowl_served=bool(profile.get_value("line","potter_bowl_served",false))
	move_pay=int(profile.get_value("line","move_pay",0))
	hot_pay=int(profile.get_value("line","hot_pay",0))
	wind_bell=bool(profile.get_value("westwind","bell",false))
	wind_runs=int(profile.get_value("westwind","runs",0))
	wind_last_charge=int(profile.get_value("westwind","charge",0))

	known_jobs=int(profile.get_value("wishes","accepted",1<<7)) | (1<<7)
	wine_delivered=bool(profile.get_value("wishes","wine_delivered",false))
	if bell_done or night_best>0:known_jobs|=1<<2
	if lamp_step>0 or lamp_worker_home:known_jobs|=1<<5
	if day_best>0 or north_beacon:known_jobs|=1<<1
	if spring.step>0 or spring.discovered:known_jobs|=1<<6
	if wind_runs>0 or wind_level>0:known_jobs|=1<<3
	if hearth_moved or bread_waiting:known_jobs|=1<<4
	if market_open or inn_runs>0 or wine_delivered:known_jobs|=1

func knows(id:int)->bool:
	return id>=0 and id<8 and (known_jobs & (1<<id))!=0

func next_wish()->int:
	if not bell_done:return -1
	if not knows(1):return 1
	if not knows(3) and (day_best>0 or lamp_step>=2):return 3
	if not knows(0) and (wind_runs>0 or lamp_worker_home):return 0
	if not knows(6) and (wine_delivered or grain_status>=1):return 6
	if not knows(4) and wind_level>0:return 4
	return -1

func sign_wish(id:int)->void:
	if id!=next_wish() or id<0:return
	known_jobs|=1<<id
	file_postmarks()
	return_from_tide_dock(0)
	return_to_wishes=id in [1,3,4]
	if id==4 and not hearth_moved:
		call_deferred("office_action",0)
	else:call_deferred("book_select",id)

func close_book()->void:
	board.hide()
	if not knows(0):
		if bell_done:open_tide_dock(true,true,true)
		else:open_bell()

func file_postmarks()->void:
	coast.snapshot(self)
	var profile:=ConfigFile.new()
	if profile.load(postmark_file())==OK:
		day_best=maxi(day_best,int(profile.get_value("port","day_best",0)));night_best=maxi(night_best,int(profile.get_value("port","night_best",0)))
		north_beacon=north_beacon or bool(profile.get_value("port","north_beacon",false));diver_lamp=diver_lamp or bool(profile.get_value("port","diver_lamp",false))
	profile.set_value("bell","family_bay",family_bay)
	profile.set_value("bell","blessed",bell_blessed);profile.set_value("bell","letter",bell_letter)
	profile.set_value("orchard","tools",orchard_tools)
	profile.set_value("orchard","mill_vane_read",mill_vane_read)
	profile.set_value("bell","run",bell_record);profile.set_value("bell","done",bell_done);profile.set_value("bell","padding",bell_padding);profile.set_value("bell","song",bell_song)
	profile.set_value("wishes","accepted",known_jobs)
	profile.set_value("wishes","wine_delivered",wine_delivered)
	profile.set_value("travel","tracked",travel_ui.selection)
	spring.save_state(profile)
	if not coast.road_order.is_empty():profile.set_value("coast","road_order",coast.road_order)
	profile.set_value("port","day_best",day_best);profile.set_value("port","night_best",night_best)
	profile.set_value("port","north_beacon",north_beacon);profile.set_value("port","diver_lamp",diver_lamp)
	profile.set_value("westwind","wallet",wind_wallet)
	profile.set_value("westwind","level",wind_level)
	profile.set_value("westwind","receipt",wind_receipt)
	profile.set_value("westwind","charge",wind_last_charge)
	profile.set_value("westwind","runs",wind_runs)
	profile.set_value("westwind","bell",wind_bell)
	profile.set_value("westwind","mountain_order",mountain_wind_order)
	profile.set_value("westwind","bread_waiting",bread_waiting)
	profile.set_value("westwind","bread_shipments",bread_shipments)
	profile.set_value("line","supper_income",lamp_supper_bonus)
	profile.set_value("line","late_worker",lamp_worker_home)
	profile.set_value("line","grain_status",grain_status)
	profile.set_value("line","grain_pay",grain_pay)
	profile.set_value("line","meal_stock",meal_stock)
	profile.set_value("line","table_inn",table_inn)
	profile.set_value("line","table_crew",table_crew)
	profile.set_value("line","inn_regular_pay",inn_regular_pay)
	profile.set_value("line","grain_position",grain_position)
	profile.set_value("line","grain_helm",grain_helm)
	profile.set_value("line","grain_heading",grain_heading)
	profile.set_value("line","grain_bumps",grain_bumps)
	profile.set_value("line","barge_heading",barge_heading)
	profile.set_value("line","barge_velocity",barge_velocity)
	profile.set_value("line","worker_ticket",worker_ticket)
	profile.set_value("line","worker_runs",worker_runs)
	profile.set_value("line","quay_mirror",quay_mirror)
	profile.set_value("line","blue_quay",lamp_step)
	profile.set_value("line","hearth_moved",hearth_moved)
	profile.set_value("line","freight_route",freight_route)
	profile.set_value("line","laurel_carried",laurel_carried)
	profile.set_value("line","last_breakfast_laurel",last_breakfast_laurel)
	profile.set_value("line","laurel_income",laurel_income)
	profile.set_value("line","market_open",market_open)
	profile.set_value("line","market_bonus",market_bonus)
	profile.set_value("line","inn_runs",inn_runs)
	profile.set_value("line","potter_bowl_served",potter_bowl_served)
	if freight_route==3:
		bread_checkpoint=spring.previous_pos if spring.active else pos;bread_heading=spring.previous_yaw if spring.active else heading
		profile.set_value("line","road_position",bread_checkpoint)
		profile.set_value("line","road_heading",spring.previous_yaw if spring.active else heading)
	profile.set_value("line","move_pay",move_pay)
	profile.set_value("line","hot_pay",hot_pay)
	var err:=profile.save(postmark_file())
	if err!=OK:push_warning("港务纪录未写入磁盘，本班成绩仍然有效")

func returning_to_lodge()->bool:
	return bread_waiting and freight_route==3 and lamp_worker_home and not worker_ticket and grain_status==0 and lamp_step==3

func open_board()->void:
	if not is_instance_valid(dock_order) and stage in ["pickup","signed"] and not is_instance_valid(porter):
		var next:="第一声港钟"
		if bell_done:
			next="去蓝棚木阶"
			if grain_status==2 and not worker_ticket:next="去晨班看看新到的粮食"
			elif grain_status==1:next="接着领粮驳进港"
			elif worker_ticket:next="送船上的窑工回家"
			elif returning_to_lodge():next="接着给月桂客舍送早餐"
			elif lamp_worker_home:next="回木阶接下一班"
			elif lamp_step==3:next="去双灯窑接晚班窑工"
			elif lamp_step==2:next="把船上的陶灯送回木阶"
			elif lamp_step==1:next="去双灯窑取陶灯"
			elif bell_song:next=["去木阶见渡工的女儿","接着送船上的家书","看看窑工烧的灯"][bell_letter]
		board.present(known_jobs,bell_done,next,next_wish()>=0)

const ArrivalFilm=preload("res://arrival_film.gd")
var arrival_history:Dictionary={}

func road_arrival()->bool:
	if coast.restoring:return false
	if stage!="pickup" or not is_instance_valid(freight):return false
	if bread_waiting and freight_route==3:return false
	if bread_waiting and freight_route==1:
		return ArrivalFilm.play(self,"road_bread",cam,[
			[bread_sites[0],1.,Vector3(3.,1.6,4.2),"伊娅：客舍昨儿把空篮子都给我送回来了，生怕我忘记他们的早饭。"],
			[truck,1.1,Vector3(-4.,2.6,5.8),"伊娅：篮子搁东岸码头了。劳你捎去月桂客舍。","接下公路班"]])
	if returning or wind_job:
		return ArrivalFilm.play(self,"return" if not wind_job else "tower_wind",cam,[
			[freight,.65,Vector3(2.8,1.65,4.4),"集市收摊了。客舍托人留的睡榻，还在路边。" if not wind_job else "灯塔等着换班，客舍把最后一袋风留给了它。"],
			[truck,1.,Vector3(4.7,2.7,6.),"先把车尾靠过来，我们好一起抬。","回到驾驶座"]])
	return ArrivalFilm.play(self,"wine",cam,[
		[freight,.65,Vector3(3.1,1.8,4.7).rotated(Vector3.UP,PI*2./3.),"酒农：你来得巧，我刚把这两坛挪出来，腰还直不起来呢。"],
		[truck,1.,Vector3(4.8,2.7,5.8),"酒农：车屁股朝我。酒神能搬家，神庙那帮人可不肯少喝一杯。","回到驾驶座"]])

func book_select(index:int)->void:
	if not knows(index) and not (index==8 and bell_done):return
	breakfast_daylight=index==8 and returning_to_lodge()
	board.hide()
	if index==8 and bell_done:
		if returning_to_lodge():office_action(4)
		elif grain_status==2 and not worker_ticket:open_tide_dock(false,true)
		else:open_tide_dock(true,true,true)
	elif index==7:open_bell()
	elif index==6:
		spring.begin()
		if spring.active:ArrivalFilm.spring_route(self)
	elif index==5:office_action(6)
	elif index==4:office.refresh(self)
	elif index==3:open_westwind()
	elif index==2:open_tide_dock(true,true,true)
	elif index==1:open_tide_dock()
	else:road_arrival()

func open_bell()->void:
	if is_instance_valid(dock_order):return
	board.hide();bell_selected=true;zephyr_selected=false;night_selected=false
	dock_order=preload("res://bell_first.gd").new();dock_order.mill_working=wind_runs>0;dock_order.tool_memory=orchard_tools;dock_order.record=bell_record;dock_order.fitted=bell_padding;dock_order.previously_paid=bell_done;dock_order.letter_history=bell_letter
	dock_order.family_bay=family_bay
	dock_order.checkpoint.connect(save_bell);dock_order.completed.connect(record_bell)
	dock_order.canal_turnoff.connect(enter_canal_from_highway,CONNECT_DEFERRED)
	dock_order.mill_turnoff.connect(visit_mill_from_highway,CONNECT_DEFERRED)
	enter_harbour_job()

func leave_roadside_scene()->void:
	fade_quay_crossing()
	return_from_tide_dock(0,false)
	hide();title.get_parent().hide();process_mode=Node.PROCESS_MODE_DISABLED
	# Release the entire old valley or workshop before loading the other one.
	await get_tree().process_frame
	await get_tree().process_frame

var coast:=preload("res://coast_calls.gd").new()
const CANAL_RETURN:=preload("res://coast_calls.gd").PORT
func enter_canal_from_highway()->void:
	if not bell_selected or not is_instance_valid(dock_order):return
	bell_record["canal_stop"]=true;file_postmarks()
	return_from_tide_dock(0,false)
	await get_tree().process_frame
	coast.enter(self)

func resume_canal_visit()->void:
	coast.resume(self)

func at_coast_return()->bool:
	return coast.berth(self)=="highway"

func return_to_highway()->void:
	if spring.active:spring.leave(false)
	if bell_record.get("rolling_canal",false):
		bell_record["yaw"]=float(bell_record.get("yaw",0.))+PI
	bell_record.erase("rolling_canal");bell_record.erase("canal_stop");file_postmarks();open_bell()

func visit_mill_from_highway()->void:
	if not bell_selected or not is_instance_valid(dock_order):return
	await leave_roadside_scene()
	open_westwind()

func save_mill_work(state:Dictionary)->void:
	if not bell_record.get("mill_stop",false):return
	known_jobs|=1<<3
	mountain_wind_order=state.duplicate(true)
	bell_record["mill_run"]=true;file_postmarks()

func save_mill_approach(state:Dictionary)->void:
	bell_record["mill_approach"]=state;file_postmarks()

func return_from_mill()->void:
	if dock_order.borrowed_truck and not dock_order.assessed:dock_order.save_mill_work()
	if bell_record.get("rolling_mill",false):
		bell_record["yaw"]=float(bell_record.get("yaw",0.))+PI
	bell_record.erase("rolling_mill");bell_record.erase("mill_approach")
	bell_record.erase("mill_stop");bell_record.erase("mill_run");file_postmarks()
	await leave_roadside_scene()
	open_bell()

func save_bell(run:Dictionary)->void:
	orchard_tools=run.get("tool_roll",orchard_tools).duplicate(true)
	bell_record=run.duplicate(true);file_postmarks()

func record_bell(song:bool,integrity:float,bought:bool)->void:
	if not bell_done:
		wind_wallet+=preload("res://bell_first.gd").fare(integrity,song,bell_record.get("repair",false))-(12 if bought else 0)
		bell_padding=bought
	bell_blessed=bell_blessed or bell_record.get("blessing",false);bell_done=true;known_jobs|=1<<2;bell_song=bell_song or song;bell_record={};file_postmarks()

func _ready()->void:
	read_postmarks()
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	var sun:=DirectionalLight3D.new()
	const Daylight:=preload("res://island_daylight.gd")
	Daylight.install(sun,env.environment,Daylight.EAST_ROAD_BEARING)
	add_child(env)
	add_child(sun)
	add_child(land)
	add_child(lodge_light);lodge_light.build(sun,env.environment,land)
	add_child(traffic)
	traffic.build(land)
	var harbour:=preload("res://bay_harbour.gd").new()
	add_child(harbour)
	harbour.build()
	add_child(port_return);port_return.build();port_return.relocated=hearth_moved;port_return.apply(wind_level,wind_bell)
	land.solids.append(Rect2(9.1,13.2,5.8,3.3))
	add_child(audio)
	audio.set_scene("yard")
	road_quay=preload("res://lamp_quay.gd").new();add_child(road_quay);road_quay.position=land.surface(WIND_DOCK+Vector2(-1,5));road_quay.oven_installed=hearth_moved;road_quay.build(lamp_step==3);road_quay.visible=lamp_step==3
	if worker_runs>0:
		welcome_inn_potter()
		inn_potter.worker.visible=not worker_ticket
	if grain_status==2:road_quay.grain_received()
	if table_inn and table_crew:road_quay.set_feast()
	truck=art.truck(self)
	wheel_traces.build(self)
	bread_case=preload("res://inn_breakfast_basket.gd").make(truck,Vector3(-2.22,1.081,.66),laurel_carried);bread_case.visible=bread_waiting and freight_route==3
	inn_table=preload("res://inn_breakfast_basket.gd").make(self,land.surface(Map.LODGE+Vector2(.8,2.4))+Vector3.UP*.87,last_breakfast_laurel);inn_table.visible=inn_runs>0 or table_inn
	if not is_instance_valid(inn_potter):
		fallback_table=art.group(self,inn_table.position-Vector3.UP*.87)
		art.box(fallback_table,Vector3.UP*.773,Vector3(1.5,.18,.98),Art.WOOD)
		for x:float in [-.60,.60]:
			for z:float in [-.35,.35]:
				art.box(fallback_table,Vector3(x,.344,z),Vector3(.095,.69,.095),Art.WOOD)
	catch_strap=art.group(truck)
	art.beam(catch_strap,Vector3(-0.62,-0.28,0),Vector3(0,0.26,0),0.052,Art.GOLD)
	art.beam(catch_strap,Vector3(0,0.26,0),Vector3(0.62,-0.28,0),0.052,Art.GOLD)
	buckle=art.ring(catch_strap,Vector3.UP*0.26,0.19,0.055,Art.CREAM)
	buckle.rotation.x=PI/2
	catch_strap.hide()
	freight=art.trolley(self)
	freight.rotation.y=PI/2
	freight.position=land.surface(Map.CELLAR+Vector2(-1.50,11.4))+Vector3.UP*0.12
	receiver=art.hero(self,"patron_wine")
	receiver.position=Vector3(185,0,-2.7)
	receiver.rotation.y=-PI/3
	receiver.scale=Vector3.ONE*0.91
	add_child(cam)
	cam.current=true
	cam.fov=54
	build_ui()
	add_station(Map.CELLAR,"酒庄取货")
	add_station(Map.STEPS,"正阶交酒")
	add_station(Map.SIDE,"侧院交酒")
	var mountain_sign:=preload("res://mill_road_sign.gd").new()
	add_child(mountain_sign);mountain_sign.position=land.surface(WIND_DOCK+Vector2(-12.,3.6))
	mountain_sign.make("铸钟山公路","双弯 · 磨坊")
	for stop:Vector2 in [WIND_DOCK,Map.GROVE,Map.LODGE]:
		var marker:=art.group(self,land.surface(stop))
		art.ring(marker,Vector3.UP*.13,3.2,.075,"#e8bc60")
		var sign:=Label3D.new();marker.add_child(sign);sign.position=Vector3.UP*3.4
		sign.font=title.get_theme_font("font");sign.font_size=32;sign.pixel_size=.018
		sign.billboard=BaseMaterial3D.BILLBOARD_ENABLED;sign.outline_size=10;sign.outline_modulate=Color("#26433b")
		sign.text="东岸面包交接" if stop==WIND_DOCK else ("静风亭 · 月桂叶" if stop==Map.GROVE else "客舍早餐桌")
		bread_sites.append(marker);marker.hide()
	if bread_waiting and freight_route==3:
		pos=bread_checkpoint;heading=bread_heading;camera_yaw=heading;altitude=land.ground(pos)
	update_pose(1)
	update_ui()
	update_stations()
	coast.install_signs(self)
	add_child(free_look);add_child(travel_ui);travel_ui.setup(self,free_look)
	if OS.get_cmdline_user_args().has("--spring-river-trial") and knows(6):call_deferred("book_select",6)
	elif OS.get_cmdline_user_args().has("--kiln-bread") and bread_waiting and freight_route==2:call_deferred("kiln_bread_trial")
	elif OS.get_cmdline_user_args().has("--mill-handover") and knows(3):call_deferred("mill_handover_trial")
	elif OS.get_cmdline_user_args().has("--lodge-breakfast") and returning_to_lodge():call_deferred("book_select",8)
	elif OS.get_cmdline_user_args().has("--blue-quay-crossing") and bell_done:call_deferred("book_select",8)
	elif bell_record.get("canal_stop",false):call_deferred("resume_canal_visit")
	elif bell_record.get("mill_stop",false):call_deferred("open_westwind")
	elif not FileAccess.file_exists(postmark_file()) or not bell_record.is_empty():call_deferred("open_bell")

func _notification(what:int)->void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready() and bell_record.get("canal_stop",false):
		if spring.active:spring.stamp()
		else:file_postmarks()

func build_ui()->void:
	var layer:=CanvasLayer.new()
	add_child(layer)
	var typeface:=preload("res://harbour_fonts.gd").body()
	for label in [title,info,controls,receipt]:
		layer.add_child(label)
		label.add_theme_font_override("font",typeface)
		label.add_theme_font_size_override("font_size",18)
		label.add_theme_color_override("font_color",Color("#fff3d8"))
		var panel:=StyleBoxFlat.new()
		panel.bg_color=Color("#193b40ed")
		panel.set_corner_radius_all(9)
		panel.content_margin_left=15
		panel.content_margin_right=15
		panel.content_margin_top=7
		panel.content_margin_bottom=7
		label.add_theme_stylebox_override("normal",panel)
	for btn:Button in [day_button,night_button,book_button]:
		layer.add_child(btn);btn.focus_mode=Control.FOCUS_NONE
		btn.add_theme_font_override("font",typeface);btn.add_theme_font_size_override("font_size",17)
		btn.add_theme_color_override("font_color",Color("#fff1cf"))
		var card:=StyleBoxFlat.new();card.bg_color=Color("#244954ef") if btn==day_button else Color("#30374eef");card.set_corner_radius_all(8)
		card.border_width_left=4;card.border_color=Color("#d7ad65") if btn==day_button else Color("#aabdda")
		btn.add_theme_stylebox_override("normal",card)
		var hov:=card.duplicate() as StyleBoxFlat;hov.bg_color=card.bg_color.lightened(0.13);btn.add_theme_stylebox_override("hover",hov)
		btn.size=Vector2(229,39);btn.position=Vector2(1027,21 if btn==day_button else 65)
	book_button.position.y=109;book_button.text="P　我的航程"
	book_button.pressed.connect(open_board)
	day_button.pressed.connect(open_tide_dock)
	night_button.pressed.connect(func():open_tide_dock(true))
	layer.add_child(tag)
	tag.build(typeface)
	receipt.position=Vector2(350,125)
	receipt.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	receipt.custom_minimum_size.x=580
	layer.add_child(port_caption);port_caption.position=Vector2(260,543);port_caption.custom_minimum_size.x=760
	port_caption.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;port_caption.add_theme_font_override("font",typeface);port_caption.add_theme_font_size_override("font_size",20)
	var back:=StyleBoxFlat.new();back.bg_color=Color("#193941ed");back.set_corner_radius_all(6);back.content_margin_top=9;back.content_margin_bottom=9
	preload("res://harbour_speech.gd").bind(port_caption)
	port_caption.add_theme_stylebox_override("normal",back);caption_style=back;port_caption.hide()
	receipt.hide()
	ordinary_title=title.get_theme_stylebox("normal")
	road_paper.bg_color=Color("#f6e8c9f4")
	road_paper.border_width_left=5
	road_paper.border_width_bottom=2
	road_paper.border_color=Color("#aa7548")
	road_paper.content_margin_left=14
	road_paper.content_margin_right=17
	road_paper.content_margin_top=6
	road_paper.content_margin_bottom=7
	road_paper.shadow_size=3
	road_paper.shadow_color=Color("#28302a44")
	title.position=Vector2(24,20)
	info.position=Vector2(24,76)
	controls.position=Vector2(24,651)
	title.add_theme_font_size_override("font_size",23)
	controls.text="W 加速    S 刹车 / 倒车    A D 转向    空格 跳 / 空中借风    E 交接    R 重试"
	add_child(spring);spring.setup(self)
	layer.add_child(board);board.selected.connect(book_select);board.closed.connect(close_book);layer.add_child(office);office.chosen.connect(office_action);open_board()

func forward_dir()->Vector2:
	return Vector2(cos(heading),-sin(heading))

func rear()->Vector2:
	return pos-forward_dir()*2.92

func target()->Vector2:
	if wind_job: return WIND_SOURCE if stage=="pickup" else WIND_DOCK
	if returning: return Map.MARKET if stage=="pickup" else Map.LODGE
	if stage=="pickup": return Map.CELLAR
	return Map.SIDE if rear().distance_to(Map.SIDE)<rear().distance_to(Map.STEPS) else Map.STEPS

func add_station(at:Vector2,caption:String)->void:
	var site:=art.group(self,land.surface(at))
	var rim:=art.ring(site,Vector3.UP*0.08,REACH,0.060,Art.GOLD)
	var material:=StandardMaterial3D.new()
	material.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	rim.material_override=material
	var beacon:=art.group(site,Vector3.UP*2.9)
	for direction in [-1,1]:
		art.beam(beacon,Vector3(0,0,direction*0.34),Vector3(0,-0.32,0),0.075,Art.GOLD)
	var tag:=Label3D.new()
	tag.font=title.get_theme_font("font")
	tag.font_size=32
	tag.pixel_size=0.015
	tag.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	tag.no_depth_test=false
	tag.outline_size=9
	tag.outline_modulate=Color("#173940")
	tag.position=Vector3.UP*0.55
	beacon.add_child(tag)
	stations.append({"at":at,"name":caption,"site":site,"beacon":beacon,"tag":tag,"material":material})

func in_reach(at:Vector2)->bool:
	return rear().distance_to(at)<=REACH

func update_stations()->void:
	for j in bread_sites.size():
		# At the lodge the open breakfast table and residents are the landmark.
		# The close-range action and voluntary T pointer remain available.
		if j==2 and lamp_worker_home:
			bread_sites[j].hide()
			continue
		bread_sites[j].visible=bread_waiting and stage=="pickup" and ((j==0 and freight_route==1) or (j>0 and freight_route==3 and (j!=1 or not laurel_carried)))
	var active:=stage in ["pickup","drive"]
	var ready:=active and in_reach(target()) and absf(speed)<=0.65 and not airborne
	if ready and not was_ready: audio.play_cue("snap")
	was_ready=ready
	for station in stations:
		var at:Vector2=station.at
		var pickup:=at==(Map.MARKET if returning else Map.CELLAR)
		var selected:=at==target() if active else at==delivered_at
		var show_it:=pickup if stage in ["pickup","loading"] else not pickup
		if stage in ["signed","unloading"]: show_it=selected
		if returning: show_it=show_it and at in [Map.MARKET,Map.LODGE,Map.GROVE]
		if at==Map.GROVE: show_it=stage in ["drive","rest"] and not rested and not wind_job
		if wind_job:
			show_it=at==WIND_SOURCE if stage in ["pickup","loading","porter_load"] else at==WIND_DOCK
		if stage in ["porter_load","porter_drop","crane"]: show_it=false
		if freight_route in [1,3] and stage=="pickup":show_it=false
		if is_instance_valid(inn_potter) and inn_potter.service_view>=0. and not inn_potter.driver_left:show_it=false
		station.site.visible=show_it
		if not show_it: continue
		station.beacon.visible=pos.distance_to(at)<38
		var highlight:=ready and selected
		var tint:=Color("#51edc3") if highlight or stage=="signed" else Color("#ffcb61")
		station.material.albedo_color=tint
		station.tag.modulate=tint
		station.beacon.position.y=3.0+sin(clock*3.2)*0.13
		var words:String=station.name
		if highlight: words+="  [E]"
		elif stage=="loading": words="装车中"
		elif stage=="unloading": words="卸货中"
		elif stage=="signed": words=exit_name+"已签收 ✓"
		station.tag.text=words

func bearing_hint(at:Vector2)->String:
	var delta:=at-rear()
	var angle:=wrapf(delta.angle()-forward_dir().angle(),-PI,PI)
	var side:="前方" if absf(angle)<0.45 else ("后方" if absf(angle)>2.45 else ("右侧" if angle>0 else "左侧"))
	return "%s %.0f 米" % [side,delta.length()]

func road_hint()->String:
	var westbound:=returning and not wind_job
	var bends:=[Vector2(68,10),Vector2(95,-10),Vector2(119,10)]
	var names:=["海崖外弯","葡萄梯田下方","柏树岬口"]
	for step in bends.size():
		var i:int=bends.size()-1-step if westbound else step
		var distance:float=(bends[i].x-pos.x)*(-1 if westbound else 1)
		if distance>2 and distance<32:
			return names[i]+" · "+bearing_hint(bends[i])
	return ""

func begin_return()->void:
	returning=true
	stage="pickup"
	health=100
	rail_hits=0
	bumps=0
	reserve=1
	elapsed=0
	impact_time=0
	lean=0
	lean_v=0
	load_offset=Vector2.ZERO
	load_velocity=Vector2.ZERO
	receipt.hide()
	freight=art.bed(self)
	freight.rotation.y=PI/2
	freight.position=land.surface(Map.MARKET+Vector2(-1.50,-16.97))+Vector3.UP*0.1
	if strap_paid:
		art.beam(freight,Vector3(-0.66,0.26,0.37),Vector3(-0.48,1.12,0.37),0.064,Art.RED)
		art.beam(freight,Vector3(-0.48,1.12,0.37),Vector3(0.48,1.12,0.37),0.064,Art.RED)
		art.beam(freight,Vector3(0.48,1.12,0.37),Vector3(0.66,0.26,0.37),0.064,Art.RED)
	add_station(Map.MARKET,"集市接睡榻")
	add_station(Map.LODGE,"客舍送客")
	add_station(Map.GROVE,"静风亭 · 可停靠")
	update_ui()
	update_stations()
	road_arrival()

func begin_wind()->void:
	wind_job=true
	stage="pickup"
	health=100
	load_offset=Vector2.ZERO
	load_velocity=Vector2.ZERO
	lean=0
	lean_v=0
	impact_time=0
	reserve=2
	gate_passed=false
	receipt.hide()
	freight=art.sack(self)
	freight.position=land.surface(WIND_SOURCE+Vector2(-2.7,-4.3))+Vector3.UP*0.12
	add_station(WIND_DOCK,"灯塔交风")
	for station in stations:
		if station.at==WIND_SOURCE: station.name="客舍取风"
	dock_gate=art.group(self,Vector3(154,0,9))
	for z in [-3.3,3.3]:
		art.cyl(dock_gate,Vector3(0,2.0,z),0.14,0.11,5.3,Art.GOLD)
		art.box(dock_gate,Vector3(0.48,4.35,z),Vector3(1.18,0.77,0.09),Art.TEAL)
	art.beam(dock_gate,Vector3(0,4.65,-3.3),Vector3(0,4.65,3.3),0.065,Art.GOLD)
	land.sign_at(Vector2(144,13),"乘风赏门")
	update_ui()
	update_stations()
	road_arrival()

func condition_name()->String:
	return "余风" if wind_job else ("安眠" if returning else "酒况")

func grade()->int:
	if health>=90: return 3
	if health>=60: return 2
	if health>=30: return 1
	return 0

func condition_grade()->String:
	return ["损坏","严重损坏","轻微破损","完整"][grade()]

func reject_order()->void:
	stage="rejected"
	speed=0
	receipt.text="拒收  ·  "+condition_grade()+"  %d%%\n%s本单无报酬  ·  R 从本单装车后重运" % [floori(health),landing_note]
	receipt.show()

func retry_delivery()->void:
	if freight.get_parent()!=truck: freight.reparent(truck,true)
	pos=departure
	heading=departure_heading
	camera_yaw=heading
	altitude=land.ground(pos)
	airborne=false
	speed=0
	vy=0
	pitch=0
	roll=0
	lean=0
	lean_v=0
	health=100
	elapsed=0
	load_offset=Vector2.ZERO
	load_velocity=Vector2.ZERO
	freight.position=Vector3(-0.9,1.1,0)
	freight.rotation=Vector3(0,PI/2,0)
	impact_time=0
	quay_tip=0
	gate_passed=false
	rested=false
	wind_used=false
	reserve=2 if wind_job else 1
	landing_note=""
	receipt.hide()
	brace_time=0
	rope_grip=Catch.new()
	reset_slip()
	stage="drive"
	audio.set_scene("road")
	update_pose(1)

func sign_order()->void:
	if grade()==0:
		reject_order()
		return
	var base:=90 if wind_job else (75 if returning else 60)
	var stars:=grade()
	var percent:int=[0,40,75,100][stars]
	var fare:=roundi(base*percent/100.0)
	var tip:=roundi(health*0.4) if stars==3 else (roundi(health*0.2) if stars==2 else 0)
	var bonus:=22 if gate_passed else 0
	var cost:=8 if strap_paid else 0
	ledger.append(fare+tip+bonus+quay_tip-cost)
	wind_wallet+=maxi(0,ledger.back());produce()
	stage="signed"
	wine_delivered=true;known_jobs|=1
	receipt.text="%s签收  ·  %s  %s %d%%\n%s运费 %d × %d%% = %d   +   小费 %d" % [exit_name,"★".repeat(stars),condition_grade(),floori(health),landing_note,base,percent,fare,tip]
	if bonus: receipt.text+="  +  乘风赏金 %d" % bonus
	if quay_tip: receipt.text+="  +  正中软垫 %d" % quay_tip
	if cost: receipt.text+="  −  绑带 %d" % cost
	receipt.text+="  =  %d 枚" % ledger.back()
	if wind_job: pass
	elif returning: receipt.text+="\n末班委托：把客舍的风囊送到灯塔   [E 接单]"
	else: receipt.text+="\n集市接睡榻送往月桂客舍   [E 接单]   [B 花 8 枚租绑带并接单]"
	receipt_base=receipt.text
	update_shift_receipt()
	receipt.show()

	file_postmarks()

func update_shift_receipt()->void:
	if stage!="signed":return
	receipt.text=receipt_base
	if dock_earnings+night_earnings>0:receipt.text+="\n船坞 %d　夜渡 %d"%[dock_earnings,night_earnings]
	if wind_job:
		var road_pay:=int(ledger.reduce(func(a,b):return a+b,0))
		receipt.text+="\n今日三单合计 %d 枚"%road_pay
		if dock_earnings+night_earnings>0:receipt.text+="　含港务委托共 %d 枚"%(road_pay+dock_earnings+night_earnings)
		receipt.text+="　·　R 重新出车"

func start_harbour_road()->void:
	if bell_record.get("canal_stop",false):
		return_to_highway();return
	if bell_record.is_empty():
		bell_record={"step":"drive","return_trip":true,"from_quay":true,"first_worked":true,"yaw":PI}
		file_postmarks()
	open_bell()

func sail_to_mountain()->void:
	if not night_selected or not is_instance_valid(dock_order) or not dock_order.can_board_mountain_truck():return
	await leave_roadside_scene()
	start_harbour_road()

func by_mountain_exit()->bool:
	return bell_done and stage in ["pickup","signed"] and freight_route!=3 and not is_instance_valid(porter) and pos.distance_to(WIND_DOCK+Vector2(-12.,0.))<4.8 and absf(speed)<1.6

func interact()->void:
	if by_mountain_exit():
		start_harbour_road();return
	if bread_waiting and stage in ["drive","pickup","signed"] and absf(speed)<1.8 and not is_instance_valid(porter):
		if freight_route==1 and pos.distance_to(WIND_DOCK)<6.0:
			freight_route=3;bread_case.get_node("LaurelSprig").visible=laurel_carried;bread_case.show();delivery_message="面包已上车　·　沿海岸返回月桂客舍";delivery_time=2.4
			file_postmarks();audio.play_cue("load");return
		if freight_route==3 and not laurel_carried and pos.distance_to(Map.GROVE)<4.8:
			laurel_carried=true;bread_case.get_node("LaurelSprig").show();delivery_message="月桂叶已包好　·　客舍加付 2 枚";delivery_time=3.2
			file_postmarks();audio.play_cue("load");return
		if freight_route==3 and pos.distance_to(Map.LODGE)<6.0:
			delivery_message="客舍早餐已签收　+%d 枚"%((8 if laurel_carried else 6)+(2 if market_open else 0)+(3 if table_inn else 0));delivery_time=7.5
			last_breakfast_laurel=laurel_carried
			inn_table.get_node("LaurelSprig").visible=last_breakfast_laurel
			if laurel_carried:laurel_income+=2;wind_wallet+=2;laurel_carried=false
			freight_route=0;bread_waiting=false;inn_runs+=1;wind_wallet+=6
			if table_inn:inn_regular_pay+=3;wind_wallet+=3
			if market_open:market_bonus+=2;wind_wallet+=2
			if is_instance_valid(inn_potter) and inn_potter.worker.visible and not potter_bowl_served:
				potter_bowl_served=true
				inn_potter.serve(inn_table)
			bread_case.hide();inn_table.show();file_postmarks();audio.play_cue("win")
			if resume_signed_after_bread:
				resume_signed_after_bread=false;stage="signed";update_shift_receipt();receipt.show()
			return
	if freight_route==3 and stage=="pickup":return
	if stage=="signed":
		if not returning: begin_return()
		elif not wind_job:
			strap_paid=false
			begin_wind()
		return
	if stage in ["porter_load","porter_drop"]:
		if porter.use():
			carry_from=freight.global_position
			stage="loading" if porter.loading else "unloading"
			duration=0.65
			handoff=0
			carry_to=truck.to_global(Vector3(-0.9,1.1,0)) if porter.loading else land.surface(porter.goal)+Vector3.UP*0.14
			porter.hide()
			porter.queue_free()
			porter=null
			audio.play_cue("load")
		return
	if stage not in ["pickup","drive"] or absf(speed)>0.65 or airborne: return
	var dest:=target()
	var dist:=rear().distance_to(dest)
	if not in_reach(dest):
		if returning and not wind_job and stage=="drive" and in_reach(Map.GROVE) and not rested:
			stage="rest"
			speed=0
			rest_time=0
			audio.play_cue("snap")
			return

		return
	delivered_at=dest
	walked=dist
	speed=0
	porter_time=0
	var taking:=stage=="pickup"
	exit_name="西风灯塔" if wind_job else ("月桂客舍" if returning else ("侧院" if dest==Map.SIDE else "正阶"))
	if taking:
		stage="porter_load"
		porter=preload("res://bay_porter.gd").new()
		add_child(porter)
		porter.begin(self,true,dest)
	else:
		stage="crane"
		quay_tip=0
		var point:=Vector2(180.65,-4.65) if dest==Map.STEPS else Vector2(186.85,5.6)
		if returning: point=Vector2(165.8,14.6) if wind_job else Vector2(3,10.7)
		crane=preload("res://quay_crane.gd").new()
		add_child(crane)
		crane.begin(self,point)
	audio.play_cue("page")

func jump()->void:
	if not spring.active and stage!="drive": return
	if not airborne:
		vy=5.8
		airborne=true
		wind_used=false
	elif reserve>0 and not wind_used:
		reserve-=1
		if wind_job: health=maxf(0,health-15)
		wind_used=true
		vy=maxf(vy,1.8)+4.6
	else: return
	audio.play_cue("wind")

func _input(event:InputEvent)->void:
	if stage!="drive" or not rope_grip.available(load_offset.y/RAIL.y,speed,catch_left,brace_time):return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:
		rope_grip.take()
		slip_caught=true
		brace_time=BRACE_DURATION
		catch_left=0
		pending_hit=0
		load_velocity.y=0
		brace_travel=BRACE_DISTANCE
		audio.play_cue("grab")

func chartered()->bool:
	return market_open and inn_runs>0 and bread_shipments>0

func produce()->void:
	if hearth_moved and not bread_waiting:bread_waiting=true;freight_route=0

func office_action(id:int)->void:
	if id==6:
		office.hide()
		if lamp_step==0 or grain_status==2:open_tide_dock(false,true)
		else:open_tide_dock(true,true)
		return
	if id==5:
		if not market_open and hearth_moved and inn_runs+bread_shipments>0 and wind_wallet>=12:
			wind_wallet-=12;market_open=true;file_postmarks();audio.play_cue("win")
		office.refresh(self);return
	if id==4:
		if bread_waiting and freight_route==2:
			office.hide();open_tide_dock(true);return
		if not bread_waiting or freight_route not in [1,3] or stage not in ["signed","pickup"] or is_instance_valid(porter):return
		if stage=="signed":resume_signed_after_bread=true;stage="pickup";receipt.hide()
		office.hide();board.hide()
		if freight_route==1:
			pos=WIND_DOCK-Vector2(2.5,0);heading=PI;camera_yaw=heading;speed=0;altitude=land.ground(pos);update_pose(1.)
		road_arrival()
		return
	if id in [1,2]:
		if bread_waiting and freight_route==0:freight_route=id;file_postmarks()
		office.refresh(self);return
	office.hide()
	if id==3:open_board();return
	if hearth_moved:open_tide_dock();return
	zephyr_selected=true;night_selected=false
	dock_order=preload("res://hearth_job.gd").new()
	dock_order.order_signed.connect(record_move);enter_harbour_job()

func record_move(level:int,pay:int,_heat:int,_route:String)->void:
	hearth_moved=true;port_return.relocated=true;port_return.apply(wind_level,wind_bell);wind_wallet+=pay;hot_pay+=18 if level==2 else 0;move_pay+=pay-(18 if level==2 else 0)
	if level==2:produce()
	file_postmarks()

func open_tide_dock(night:=false,commission:=false,from_bell:=false)->void:
	if is_instance_valid(dock_order) or stage not in ["pickup","signed"]: return
	board.hide()
	zephyr_selected=false
	night_selected=night
	dock_order=preload("res://lamp_night.gd").new() if night else preload("res://tide_dock.gd").new()
	dock_order.table_inn=table_inn;dock_order.table_crew=table_crew
	if night:
		dock_order.wish_id=next_wish();dock_order.wish_mask=known_jobs;dock_order.quay_welcome=quay_welcome;quay_welcome=""
		dock_order.wish_accepted.connect(sign_wish)
		dock_order.bell_boarding=from_bell;dock_order.letter_stage=bell_letter;dock_order.letter_progress.connect(record_bell_letter);dock_order.harbor_bell=bell_done;dock_order.harbor_song=bell_song
		dock_order.fruit_reserved=spring.night_stock;dock_order.fruit_sold_before=spring.night_sales>0;dock_order.fruit_signed.connect(spring.kiln_signed)
		dock_order.day_shift.connect(lamp_day_shift)
		dock_order.mountain_road.connect(sail_to_mountain,CONNECT_DEFERRED)
		dock_order.grain_status=grain_status;dock_order.grain_origin=grain_position;dock_order.helm_origin=grain_helm
		dock_order.saved_yaw=grain_heading;dock_order.barge_yaw=barge_heading;dock_order.barge_velocity=barge_velocity;dock_order.grain_bumps=grain_bumps;dock_order.mill_trade=wind_level>0
		dock_order.grain_progress.connect(record_grain_progress);dock_order.grain_signed.connect(record_grain_delivery)
		dock_order.mirror_built=quay_mirror;dock_order.available_funds=wind_wallet;dock_order.mirror_order.connect(order_quay_mirror);dock_order.paid_crossings=worker_runs;dock_order.board_at_quay=commission;dock_order.worker_aboard=worker_ticket;dock_order.worker_boarded.connect(record_worker_ticket);dock_order.oven_installed=hearth_moved;dock_order.has_market=market_open;dock_order.worker_signed=lamp_worker_home;dock_order.worker_home.connect(record_worker_home);dock_order.works=lamp_step;dock_order.works_changed.connect(save_lamp);dock_order.change_shift.connect(lamp_road_shift)
		dock_order.bread_fare=kiln_fare();dock_order.beacon_unlocked=north_beacon;dock_order.bread_loaded=bread_waiting and freight_route==2
		dock_order.basket_delivered.connect(record_basket)
	else:
		dock_order.meal_stock=meal_stock;dock_order.table_served.connect(record_table)
		dock_order.grain_arrived=grain_status==2;dock_order.tower_lit=north_beacon;dock_order.blue_focus=commission;dock_order.regular=lamp_worker_home;dock_order.blue_step=lamp_step;dock_order.take_watch.connect(start_lamp_watch)
		dock_order.lamp_unlocked=diver_lamp;dock_order.has_market=market_open;dock_order.has_bakery=hearth_moved;dock_order.has_loaf=bread_waiting
	enter_harbour_job()

func record_bell_letter(next:int)->void:
	if next!=bell_letter+1 or next>2:return
	bell_letter=next
	if next==2:wind_wallet+=5
	file_postmarks()

func save_lamp(value:int)->void:
	if value>0:known_jobs|=1<<5
	if value!=lamp_step+1:return
	lamp_step=value
	if value==3:
		road_quay.show();road_quay.animate(road_quay.END_OF_SHIFT)
		if not bread_waiting:bread_waiting=true;freight_route=0
	file_postmarks()

func fade_quay_crossing()->void:
	if DisplayServer.get_name()=="headless":return
	var image:=get_viewport().get_texture().get_image()
	if image==null or image.is_empty():return
	var layer:=CanvasLayer.new();layer.layer=12;get_tree().root.add_child(layer)
	var still:=TextureRect.new();layer.add_child(still);still.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	still.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;still.mouse_filter=Control.MOUSE_FILTER_IGNORE;still.texture=ImageTexture.create_from_image(image)
	var tween:=layer.create_tween();tween.tween_property(still,"modulate:a",0.,.65);tween.tween_callback(layer.queue_free)

func start_lamp_watch()->void:
	fade_quay_crossing()
	return_from_tide_dock(0,false)
	if bell_record.get("canal_stop",false):bell_record["coast_role"]="night";file_postmarks()
	if lamp_step==0:save_lamp(1)
	open_tide_dock(true)
	if lamp_step!=2 and not worker_ticket and grain_status!=1:dock_order.depart_blue_quay()

func lamp_day_shift()->void:
	if bell_record.get("canal_stop",false):bell_record["coast_role"]="day";file_postmarks()
	fade_quay_crossing()
	return_from_tide_dock(dock_order.total if dock_order.stage=="signed" else 0)
	open_tide_dock(false,true)

func record_table(who:String)->void:
	if meal_stock<=0 or who not in ["inn","crew"]:return
	if (who=="inn" and table_inn) or (who=="crew" and table_crew):return
	if who=="inn":table_inn=true;inn_table.show()
	else:table_crew=true
	meal_stock-=1
	if table_inn and table_crew:road_quay.set_feast()
	file_postmarks()

func record_grain_progress(barge:Vector2,helm:Vector2,yaw:float,bumps:int,barge_yaw:float,velocity:Vector2)->void:
	if grain_status==2:return
	grain_status=1;grain_position=barge;grain_helm=helm;grain_heading=yaw;grain_bumps=bumps;barge_heading=barge_yaw;barge_velocity=velocity
	file_postmarks()

func record_grain_delivery(bumps:int)->void:
	if grain_status!=1:return
	grain_status=2;grain_bumps=bumps;grain_pay=12+(2 if bell_done else 0)+maxi(0,6-2*bumps)+(6 if wind_level>0 else 0)
	wind_wallet+=grain_pay;meal_stock=1
	if not bread_waiting:bread_waiting=true;freight_route=0
	road_quay.grain_received();file_postmarks()

func can_board_at_road()->bool:
	return lamp_step==3 and stage in ["pickup","signed"] and not is_instance_valid(porter) and absf(speed)<1.5 and pos.distance_to(WIND_DOCK)<7.

func order_quay_mirror()->void:
	if quay_mirror or not lamp_worker_home or not bell_done or wind_wallet<6:return
	if not is_instance_valid(dock_order) or not dock_order.has_method("fit_mirror"):return
	quay_mirror=true;wind_wallet-=6;file_postmarks()
	dock_order.fit_mirror(wind_wallet)

func record_worker_ticket()->void:
	if worker_ticket:return
	if is_instance_valid(inn_potter):inn_potter.worker.hide()
	worker_ticket=true;file_postmarks()
func welcome_inn_potter()->void:
	if is_instance_valid(inn_potter):
		inn_potter.worker.show();inn_potter.armed=true;inn_potter.greeting=-1.
		return
	inn_potter=preload("res://inn_potter.gd").new()
	if is_instance_valid(fallback_table):fallback_table.hide()
	land.add_child(inn_potter);inn_potter.build(land)
	if potter_bowl_served:inn_potter.set_place()
func record_worker_home()->void:
	if not worker_ticket:return
	worker_ticket=false;lamp_worker_home=true;worker_runs+=1;wind_wallet+=8;welcome_inn_potter();file_postmarks()
	if is_instance_valid(dock_order):dock_order.available_funds=wind_wallet
func lamp_road_shift()->void:
	fade_quay_crossing()
	return_from_tide_dock(dock_order.total if dock_order.stage=="signed" else 0)
	if bell_record.get("canal_stop",false):
		bell_record.erase("coast_previous");bell_record["coast_role"]="farm"
	if stage=="signed" and bread_waiting and freight_route in [0,1,3]:resume_signed_after_bread=true;receipt.hide();stage="pickup"
	pos=WIND_DOCK-Vector2(2.5,0);heading=PI;camera_yaw=PI;speed=0;altitude=land.ground(pos)
	if bread_waiting and freight_route==0:office_action(1);office.hide()
	delivery_message="船夫系好缆绳 · 东岸木阶到了";delivery_time=2.5
	update_pose(1.)

# Standalone rehearsal starts on the same delivery pad as the campaign.
func kiln_bread_trial()->void:
	arrival_history["night_freight"]=true
	open_tide_dock(true)
	if not is_instance_valid(dock_order):return
	var ferry=dock_order
	ferry.pos=ferry.PORTS[3]+Vector2(-1.8,-1.4)
	ferry.port=ferry.nearest_port()
	ferry.heading=.86
	ferry.view_heading=ferry.heading
	ferry.first_look=0.
	ferry.states[1]=1
	ferry.seats.append(1)
	ferry.sync_guests()
	ferry.pose(1.,0.)
	ferry.say("灯匠：就是这家。师傅，把接篮子的绳放下来！",5.2)
	ferry.ui_update()

func mill_handover_trial()->void:
	var profile:=ConfigFile.new()
	if profile.load(postmark_file())!=OK:return
	var packed_wind:int=profile.get_value("mill_trial","wind",0)
	if packed_wind not in [74,88]:return
	arrival_history["mill"]=true
	book_select(3)
	if not is_instance_valid(dock_order):return
	dock_order.retry_from_bank()
	dock_order.pos=dock_order.Terrain.MILL_PORT
	dock_order.altitude=dock_order.land.ground(dock_order.pos)
	dock_order.charge=float(packed_wind)
	dock_order.notify_time=0.

func open_westwind()->void:
	if is_instance_valid(dock_order) or stage not in ["pickup","signed"] or is_instance_valid(porter):return
	board.hide()
	zephyr_selected=true
	dock_order=preload("res://zephyr_job.gd").new()
	dock_order.approach_record=bell_record.get("mill_approach",{}).duplicate(true)
	dock_order.rolling_arrival=bell_record.get("rolling_mill",false)
	dock_order.approach_saved.connect(save_mill_approach)
	dock_order.roadside=bell_record.get("mill_stop",false)
	dock_order.vane_read=mill_vane_read
	dock_order.vane_tested.connect(func():mill_vane_read=true;file_postmarks())
	dock_order.tools_returned=orchard_tools.get("phase",0)==preload("res://orchard_tool_roll.gd").Phase.SAFE
	dock_order.orchard_clue=bell_record.get("tool_roll",orchard_tools).get("clue",false)
	dock_order.mill_run=mountain_wind_order.duplicate(true)
	dock_order.resume_loan=bell_record.get("mill_run",false)==true
	dock_order.mill_run_saved.connect(save_mill_work)
	dock_order.roadside_loaded=dock_order.roadside and not bell_record.get("return_trip",false)
	dock_order.wallet=wind_wallet
	dock_order.season=wind_runs
	dock_order.bakery_moved=hearth_moved
	dock_order.charter_branch=chartered()
	dock_order.prior_level=wind_level
	dock_order.bell_returned=wind_bell
	dock_order.previous_receipt=wind_receipt
	dock_order.rent_requested.connect(rent_hood)
	dock_order.order_signed.connect(record_westwind)
	enter_harbour_job()

func rent_hood()->void:
	if not zephyr_selected or dock_order.rented or dock_order.stage!="offer":return
	var cost:int=dock_order.HOOD_COST
	var paid:=wind_wallet>=cost
	if paid:wind_wallet-=cost
	dock_order.set_rented(paid,wind_wallet)
	if paid:
		if dock_order.get("borrowed_truck"):dock_order.save_mill_work()
		else:file_postmarks()

func kiln_fare()->int:
	return 8+(2 if bell_done else 0)+(2 if market_open else 0)+(2 if lamp_worker_home and hearth_moved else 0)

func record_basket()->void:
	if not bread_waiting or freight_route!=2 or not night_selected or zephyr_selected:return
	bread_waiting=false;freight_route=0;bread_shipments+=1;wind_wallet+=8+(2 if bell_done else 0)
	if lamp_worker_home and hearth_moved:lamp_supper_bonus+=2;wind_wallet+=2
	if market_open:market_bonus+=2;wind_wallet+=2
	file_postmarks()

func record_westwind(level:int,pay:int,charge:int,route:String)->void:
	if dock_order.get("borrowed_truck"):
		bell_record.erase("mill_run");mountain_wind_order={}
	if level==2 and not bread_waiting:bread_waiting=true;freight_route=0 if hearth_moved else 2
	produce()
	if grain_status==2:meal_stock=mini(int(not table_inn)+int(not table_crew),meal_stock+1)
	wind_bell=wind_bell or dock_order.chime_taken
	port_return.apply(level,wind_bell)
	wind_wallet+=pay;wind_level=level;wind_runs+=1;wind_last_charge=charge
	wind_receipt="%s　余风 %d　运费 %d 枚"%[route,charge,pay]
	file_postmarks()

func enter_harbour_job()->void:
	dock_order.set_meta("arrival_history",arrival_history)
	get_parent().add_child(dock_order)
	dock_order.left_dock.connect(leave_current_job)
	title.get_parent().hide()
	hide()
	audio.bg.stream_paused=true
	process_mode=Node.PROCESS_MODE_DISABLED
	if dock_order.has_method("winch_wind"):
		if not dock_order.get("roadside"):ArrivalFilm.mill(dock_order)
	elif dock_order.has_method("depart_blue_quay"):ArrivalFilm.night(dock_order)
	elif dock_order.has_method("start_voyage"):ArrivalFilm.dock(dock_order)

func leave_current_job(pay:int)->void:
	if zephyr_selected and bell_record.get("mill_stop",false):
		return_from_mill();return
	if bell_record.get("canal_stop",false) and coast.role(self) in ["day","night"]:
		return_from_tide_dock(pay,false);coast.land_from_shift(self);return
	var was_bell:=bell_selected
	var was_manifest:=return_to_wishes
	var was_harbour:=night_selected
	var newly_lit:=not was_harbour and not zephyr_selected and not was_bell and not north_beacon and pay>0
	return_from_tide_dock(pay)
	if was_bell:return
	if was_manifest:
		return_to_wishes=false
		quay_welcome="守塔人：看北岬！你送来的镜片，今晚第一次照到了港里。" if newly_lit else ""
		call_deferred("open_tide_dock",true,true,true)
	elif was_harbour or not knows(0):call_deferred("open_board")

func return_from_tide_dock(pay:int,show_book:=true)->void:
	if pay>0 and not zephyr_selected:
		produce()
		wind_wallet+=maxi(0,pay-(night_best if night_selected else day_best))
		if night_selected:
			night_earnings=maxi(night_earnings,pay);night_best=maxi(night_best,pay)
			diver_lamp=diver_lamp or dock_order.states[1]==2
		else:
			dock_earnings=maxi(dock_earnings,pay);day_best=maxi(day_best,pay);north_beacon=true
		file_postmarks()
	var ferry_invited:bool=bell_selected and dock_order.take_ferry
	if bell_selected and dock_order.stage=="invite":
		bell_record={};file_postmarks()
	var show_port:bool=zephyr_selected and dock_order.assessed
	dock_order.hide()
	dock_order.set_process_unhandled_key_input(false)
	dock_order.queue_free()
	dock_order=null
	process_mode=Node.PROCESS_MODE_INHERIT
	show()
	title.get_parent().show()
	cam.current=true
	audio.bg.stream_paused=false
	update_ui()
	update_shift_receipt()
	if bell_selected:
		bell_selected=false
		if ferry_invited:call_deferred("open_tide_dock",true,false,true)
		elif show_book:call_deferred("open_board")
	if show_port and wind_level>0:port_view=4.6;port_talk=0.;port_return_tick(.016)

func port_return_tick(dt:float)->void:
	port_return.tick(dt)
	port_talk=maxf(0,port_talk-dt)
	if port_view>0:
		port_view=maxf(0,port_view-dt)
		var focus:=port_return.position+Vector3(0,2.48,-.7)
		var dir:=Vector3(-5.9,4.2,-8.6)
		var camera_goal:=Transform3D(Basis.looking_at(-dir,Vector3.UP),focus+dir)
		var blend:=smoothstep(0,.80,port_view)
		cam.transform=cam.transform.interpolate_with(camera_goal,blend)
	var nearby:=pos.distance_to(Vector2(12,11.7))<6.9 and absf(speed)<1.4
	port_caption.visible=not board.visible and (port_view>.23 or port_talk>0 or nearby and wind_level>0)
	if port_caption.visible:
		if hearth_moved:port_caption.text="粮站管事：「伊娅搬到潮汐船坞了，蓝棚里烤的是咱们磨坊的新粉。」" if port_talk>0 else "西湾粮站　·　磨坊供粉，送往船坞　 Q 听街坊说"
		elif port_talk>0:port_caption.text="伊娅：「第一炉给街坊。这一块带回路上。」" if wind_level==2 else "码头工：「起重机动了！下一船麦子赶得上潮水。」"
		elif port_view>.23:port_caption.text=("西湾回访　·　伊娅给冥河夜渡留了一篮面包" if wind_level==2 else "西湾回访　·　粮袋正从磨坊进港")+"　　 Q 听街坊说"
		else:port_caption.text="Q　和面包摊的街坊聊聊"

func _unhandled_key_input(event:InputEvent)->void:
	if not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode==KEY_F:
		var berth_id:=coast.berth(self)
		if berth_id!="":
			coast.switch_at(self,berth_id);get_viewport().set_input_as_handled();return
	if spring.active:
		if event.keycode==KEY_TAB or spring.chart.visible and event.keycode==KEY_ESCAPE:
			spring.chart.visible=not spring.chart.visible;spring.chart.queue_redraw()
			get_viewport().set_input_as_handled();return
		if spring.chart.visible:get_viewport().set_input_as_handled();return
		if event.keycode==KEY_E:spring.use()
		elif event.keycode==KEY_Q:
			if not spring.night_depart():spring.turn_cart()
		elif event.keycode==KEY_SPACE and not spring.testing and spring.transfer<=0.:jump()
		elif event.keycode==KEY_ESCAPE:
			if bell_record.get("canal_stop",false):
				if spring.step==1 or spring.picked:spring.chart.show();spring.chart.queue_redraw()
				else:coast.switch_at(self,"farm")
			else:spring.leave()
		get_viewport().set_input_as_handled();return
	if office.visible:
		match event.keycode:
			KEY_H:office_action(0)
			KEY_1:office_action(1)
			KEY_2:office_action(2)
			KEY_3:office_action(5)
			KEY_4:office_action(6)
			KEY_ENTER:office_action(4)
			KEY_ESCAPE,KEY_P:office_action(3)
		get_viewport().set_input_as_handled();return
	if board.visible:
		match event.keycode:
			KEY_ENTER,KEY_KP_ENTER:book_select(board.current)
			KEY_ESCAPE,KEY_P:close_book()
			KEY_B:book_select(7)
			KEY_G:book_select(6)
			KEY_L:book_select(5)
			KEY_H:book_select(4)
			KEY_V:book_select(3)
			KEY_N:book_select(1)
			KEY_M:book_select(2)
			KEY_E:book_select(0)
		get_viewport().set_input_as_handled();return
	match event.keycode:
		KEY_P:open_board()
		KEY_L,KEY_V,KEY_N,KEY_M:
			if stage in ["pickup","signed"] and not is_instance_valid(porter):
				var shortcut:int={KEY_L:5,KEY_V:3,KEY_N:1,KEY_M:2}[event.keycode]
				book_select(shortcut)
		KEY_E: interact()
		KEY_B:
			if stage=="signed" and not returning:
				strap_paid=true
				begin_return()
		KEY_Q:
			if can_board_at_road():
				fade_quay_crossing();open_tide_dock(true,true);get_viewport().set_input_as_handled();return
			if wind_level>0 and not is_instance_valid(porter) and (port_view>0 or pos.distance_to(Vector2(12,11.7))<6.9):
				port_talk=3.5;audio.play_cue("page");return
			if is_instance_valid(porter) and porter.held: porter.rotate_load()
		KEY_TAB:
			if is_instance_valid(porter) and not porter.held:
				stage="pickup" if porter.loading else "drive"
				if not porter.loading:
					freight.reparent(truck,true)
					freight.position=Vector3(-0.9+load_offset.x,1.10,load_offset.y)
				porter.queue_free()
				porter=null
		KEY_SPACE:
			if stage=="crane": crane.release()
			else: jump()
		KEY_R:
			if stage=="rejected": retry_delivery()
			else: get_tree().reload_current_scene()

func clear_for(center:Vector2,yaw:float)->bool:
	var f:=Vector2(cos(yaw),-sin(yaw))
	var side:=f.orthogonal()*0.84
	for offset in [-2.35,0.0,2.35]:
		if not land.valid(center+f*float(offset)+side) or not land.valid(center+f*float(offset)-side): return false
	return true

func drive(dt:float,throttle:float,steer:float)->void:
	var f:=forward_dir()
	var side:=f.orthogonal()
	var incline:=land.ground(pos+f*0.5)-land.ground(pos-f*0.5)
	var bank:=land.ground(pos+side*0.5)-land.ground(pos-side*0.5)
	var old:=speed
	var prev_yaw:=heading
	var road_distance:=land.lane_distance(pos)
	var loose:=smoothstep(2.8,6.2,road_distance)
	speed=chassis.accelerate(dt,speed,throttle,9.8,3.8,incline,loose)
	var yaw:=heading-chassis.steer(dt,steer,speed)*dt*(1.25 if not airborne else .46)
	var motion:=chassis.roll(dt,Vector2(cos(yaw),-sin(yaw)),speed,loose,airborne)*dt
	var before:=pos
	if spring.active and absf(speed)>5.:
		motion+=side*steer*spring.shower.wetness*clampf((absf(speed)-5.)*.21,0.,.95)*dt
	if clear_for(pos+motion,yaw):
		pos+=motion
		heading=yaw
	else:
		if absf(speed)>3.1:
			bumps+=1
			if stage=="drive": warn_damage("撞上障碍",absf(speed)*(0.95+0.065*absf(speed)))
			lean_v+=1.8
			audio.play_cue("bonk")
		speed=0;chassis.reset()
	var floor_y:=land.ground(pos)
	if airborne:
		vy-=13.0*dt
		altitude+=vy*dt
		if altitude<=floor_y:
			airborne=false
			altitude=floor_y
			if stage=="drive":
				warn_damage("重落地",maxf(0,-vy-6.0)*0.85)
				lean_v+=minf(2.8,absf(vy)*0.18)
			audio.play_cue("land")
	else: altitude=floor_y
	pitch=lerpf(pitch,clampf(atan(incline)+chassis.pitch,-0.45,0.45),minf(1,dt*8))
	roll=lerpf(roll,clampf(-atan(bank)-steer*speed*0.012,-0.5,0.5),minf(1,dt*8))
	var force:=-bank*10.0-steer*speed*absf(speed)*0.12
	lean_v+=(force-32*lean-5.0*lean_v)*dt
	lean+=lean_v*dt
	lean=clampf(lean,-0.49,0.49)
	if stage=="drive":
		var roughness:=smoothstep(1.9,6.0,road_distance)*smoothstep(8,14,pos.x)*(1.0-smoothstep(35,43,pos.x))
		if pos.x>146 and pos.x<160 and pos.y>5.5: roughness=0.92
		if pos.x>42 and pos.x<142:
			roughness=smoothstep(1.8,5.2,road_distance)
		var exposure:=smoothstep(77,85,pos.x)*(1-smoothstep(108,117,pos.x))*smoothstep(-5,4,pos.y)
		var crosswind:=exposure*(3.8+2.8*sin(clock*2.1))*clampf(absf(speed)/5,0,1)
		var shake:=roughness*sin(pos.x*2.8+pos.y)*clampf(absf(speed)/8.2,0.0,1.3)
		var strain:=maxf(0,absf(speed)-5.2)*roughness*(absf(bank)+0.12)
		health=maxf(0,health-strain*dt*1.8)
		if returning and not wind_job:
			# Rough ground, sharp braking and cornering disturb the sleeper.
			var jolt:=absf(speed-old)/maxf(dt,0.001)+absf(speed*angle_difference(prev_yaw,heading))/maxf(dt,0.001)
			health=maxf(0,health-(maxf(0,jolt-5.5)*0.85+absf(shake)*0.55)*dt)
		for i in (0 if returning else 2):
			var jar: Node3D=freight.get_node("Amphora"+str(i))
			jar.rotation.x=lean*(0.40+i*0.09)+shake*(0.085+i*0.035)
			jar.rotation.z=shake*0.038+incline*0.12
		var yaw_rate:=angle_difference(prev_yaw,heading)/maxf(dt,0.001)
		var force_deck:=Vector2(-(speed-old)/maxf(dt,0.001)-9.8*incline,speed*yaw_rate-9.8*bank)
		force_deck.y+=crosswind*cos(heading)
		var assist_dt:=minf(dt,brace_time)
		if assist_dt>0 and brace_travel>0:
			force_deck.y*=0.20
			load_velocity=load_velocity.move_toward(Vector2.ZERO,6.0*assist_dt)
		slide_load(force_deck,dt)
		if assist_dt>0:
			var pull:=minf(brace_travel,minf(absf(load_offset.y),Catch.grip_step(assist_dt)))
			load_offset.y=move_toward(load_offset.y,0,pull)
			brace_travel-=pull
			brace_time=maxf(0,brace_time-dt)
		if wind_job and not gate_passed and absf(pos.x-154)<1.3 and absf(pos.y-9)<2.65 and wind_used and altitude-floor_y>0.5:
			gate_passed=true
			audio.play_cue("win")
		freight.position=Vector3(-0.9+load_offset.x,1.10,load_offset.y)
		if rope_grip.tick(load_offset.y/RAIL.y,speed,catch_left,brace_time,before.distance_to(pos)):audio.play_cue("buckle")
		freight.rotation.x=-lean*0.48
		freight.rotation.z=lerpf(freight.rotation.z,clampf((speed-old)*0.24,-0.12,0.12),minf(1,dt*10))
	var trail_surface:=2 if loose>.5 else (1 if chassis.slip>.68 else 0)
	if absf(pos.x-Map.LODGE.x)<4.9 and absf(pos.y-Map.LODGE.y)<2.9:
		trail_surface=3
	wheel_traces.update(dt,before.distance_to(pos),trail_surface)
	for wheel in get_tree().get_nodes_in_group("wheels"): wheel.rotation.z-=speed*dt*1.3

func warn_damage(reason:String,loss:float)->void:
	if loss<=0: return
	if bell_padding:loss*=.80;reason+=" · 钟毡缓冲"
	health=maxf(0,health-loss)
	if loss>=0.5:
		rail_loss=roundi(loss)
		last_warning=reason
		impact_time=1.05

func reset_slip()->void:
	slip_caught=false
	slip_side=0
	catch_left=0
	calm_time=0
	pending_hit=0

func track_slip(force:float,grip:float,dt:float)->void:
	var v:=load_velocity.y
	var side:=int(signf(v))
	var remaining:=RAIL.y-load_offset.y*side
	var pushing:float=force*slip_side
	if slip_side!=0:
		if catch_left>0:
			catch_left=maxf(0,catch_left-dt)
			if catch_left<=0 and pending_hit>0:
				rail_impact(pending_hit)
				pending_hit=0
		var settled:=absf(v)<0.16 and pushing<grip
		calm_time=calm_time+dt if settled else 0.0
		if brace_time<=0 and (calm_time>0.25 or v*slip_side< -0.30):
			if pending_hit>0 and catch_left>0: return
			reset_slip()
	if slip_side!=0 or side==0 or absf(speed)<0.5: return
	var outward_accel:=maxf(0,force*side-grip*0.81)
	if Catch.reaches_rail(remaining,absf(v),outward_accel,.38):
		slip_side=side
		catch_left=CATCH_WINDOW


func rail_impact(impact:float)->void:
	if impact<=1.05: return
	rail_hits+=1
	warn_damage("撞栏",clampi(roundi((impact-0.75)*1.65),1,10))
	lean_v+=signf(load_offset.y)*minf(2,impact*0.38)
	audio.play_cue("bonk")

func slide_load(accel:Vector2,dt:float)->void:
	var impact:=0.0
	for axis in 2:
		var force:=clampf(accel[axis],-22,22)
		var v:=load_velocity[axis]
		var grip:=(6.3 if axis==0 else 4.2)*(2.15 if strap_paid else (0.8 if wind_job else 1.0))
		if axis==1:
			grip+=2.2*(1-smoothstep(3.5,5.8,absf(speed)))
			track_slip(force,grip,dt)
			if slip_caught and force*slip_side>0: grip*=2.0
		if absf(v)<0.025 and absf(force)<grip:
			load_velocity[axis]=0
			continue
		# Integrate applied force, then let dry friction stop the load where it lies.
		v=move_toward(v+force*dt,0.0,grip*0.81*dt)
		var place:=load_offset[axis]+v*dt
		if absf(place)>=RAIL[axis] and signf(v)==signf(place):
			place=signf(place)*RAIL[axis]
			if axis==1 and catch_left>0 and signf(v)==slip_side:
				pending_hit=maxf(pending_hit,absf(v))
			else:
				impact=maxf(impact,absf(v))
			v=0
		load_offset[axis]=place
		load_velocity[axis]=v
	rail_impact(impact)

func load_state()->String:
	if impact_time>0: return last_warning+" −%d" % rail_loss
	var hand:=rope_grip.hint(load_offset.y/RAIL.y,speed,catch_left,brace_time)
	if hand!="":return hand
	if pos.x>81 and pos.x<113 and pos.y>1 and absf(speed)>4: return "横风 · 向背风侧收线"
	if absf(speed)>5.4 and pos.x>146 and pos.x<160 and pos.y>5.5:
		return "石堤颠簸 · 松油"
	if returning and not wind_job and absf(lean)>0.30: return "睡神翻身 · 放缓转向"
	return ""

func update_pose(dt:float)->void:
	var previous_pose:=cam.transform
	truck.position=Vector3(pos.x,altitude+0.08,pos.y)
	truck.rotation=Vector3(roll,heading,pitch)
	var lodge_approach:bool=stage in ["pickup","drive"] and not spring.active
	if returning_to_lodge() and lodge_approach:breakfast_daylight=true
	lodge_light.follow(dt,truck,lodge_approach,airborne,breakfast_daylight)
	camera_yaw=lerp_angle(camera_yaw,heading,minf(1,dt*3.5))
	var ahead:=Vector3(cos(camera_yaw),0,-sin(camera_yaw))
	var focus:=Vector3(pos.x,land.ground(pos)+0.9,pos.y)
	var bakery_run:=bread_waiting and freight_route in [1,3] and stage=="pickup"
	var framed:=not bakery_run and (stage in ["loading","unloading","signed","porter_load","porter_drop"] or (stage=="pickup" and rear().distance_to(target())<10))
	view_blend=move_toward(view_blend,1.0 if framed else 0.0,dt*1.8)
	var flank:=Vector3(-ahead.z,0,ahead.x)
	cam.position=focus-ahead*lerpf(10.8,8.5,view_blend)+flank*6.6*view_blend+Vector3.UP*lerpf(7.1,8.7,view_blend)
	var look:=focus+ahead*3.5
	if framed:
		look=look.lerp((truck.global_position+freight.global_position)*0.5+Vector3.UP*0.8,view_blend)
	if bakery_run:
		var quay_weight:=1.-smoothstep(6.,20.,pos.distance_to(WIND_DOCK))
		var dock_look:=truck.position+Vector3(-.8,1.05,0)
		cam.position=cam.position.lerp(dock_look+Vector3(2.7,9.6,9.5),quay_weight)
		look=look.lerp(dock_look,quay_weight)
	if bakery_run and view_blend<.01:
		var approach:=1.-smoothstep(27.,42.,pos.distance_to(land.LODGE))
		# The delivery van stays low in the frame, with the bend and skyline above the bed.
		var bend_view:=smoothstep(5.,10.,pos.x)*(1.-smoothstep(14.,20.,pos.x))
		var lane_camera:=focus-ahead*9.8+flank*lerpf(-1.15,.72,bend_view)+Vector3.UP*lerpf(4.35,5.95,bend_view)
		cam.position=cam.position.lerp(lane_camera,approach)
		look=look.lerp(focus+ahead*6.8-flank*2.20+Vector3.UP*.42,approach)
	var mode:="road"
	if is_instance_valid(porter) or stage in ["loading","unloading"]:
		mode="porter"
		# Look through the open face of each depot, independently of the parked truck.
		var offset:=Vector3(5.0,12.5,-8.0)
		if returning and not wind_job: offset=Vector3(-5.0,12.5,8.0)
		var subject:Vector3=porter.follow_anchor if is_instance_valid(porter) else freight.global_position
		look=truck.global_position.lerp(subject,0.78)+Vector3.UP*0.65
		cam.position=look+offset
	elif stage=="crane":
		mode="crane"
		var mid:Vector3=(crane.start+crane.pad)*0.5
		var side:Vector3=crane.axis.cross(Vector3.UP)
		var subject:Vector3=mid.lerp(freight.global_position,0.48).lerp(crane.pad,0.20)
		if shot_mode!=mode: hook_focus=subject
		hook_focus=hook_focus.lerp(subject,1-exp(-8.0*dt))
		look=hook_focus+Vector3.UP*0.8
		cam.position=look+(side*0.82+Vector3.UP*0.85)*(9.0+crane.length*0.45)
	cam.look_at(look)
	if mode!=shot_mode:
		shot_mode=mode
		shot_from=previous_pose
		shot_blend=0
	if shot_blend<1:
		shot_blend=minf(1,shot_blend+dt/0.46)
		cam.transform=shot_from.interpolate_with(cam.transform,smoothstep(0,1,shot_blend))

	if is_instance_valid(porter): porter.cutaway.update(cam,porter.courier)
	if is_instance_valid(inn_potter) and inn_potter.worker.visible:inn_potter.frame_service(cam,dt,speed)

func update_ui()->void:
	wear.update(freight,"sack" if wind_job else ("couch" if returning else "wine"),health)
	if board.visible and stage not in ["pickup","signed"]:board.hide()
	catch_strap.visible=stage=="drive" and (catch_left>0 or brace_time>0)
	if catch_strap.visible:
		catch_strap.position=Vector3(-0.9+load_offset.x,1.68,slip_side*1.14)
		catch_strap.scale.y=1.0+0.35*(1.0-catch_left/CATCH_WINDOW) if catch_left>0 else 0.92
		buckle.scale=Vector3.ONE*(1+0.38*sin(PI*catch_left/CATCH_WINDOW))
	var zone:="酒庄" if pos.x<7 else ("葡萄园" if pos.x<42 else ("岬角山道" if pos.x<145 else ("西湾石桥" if pos.x<161 else "神庙集市")))
	title.text="灯塔末班   /   "+zone if wind_job else ("月桂归客" if returning else "西湾酒单")+"   /   "+zone
	controls.text="WASD 搬运工移动    E 抬起 / 放下 / 交接    Q 转货    Tab 回车调整停车" if is_instance_valid(porter) else "W 加速    S 刹车 / 倒车    A D 转向    空格 跳 / 空中借风    E 下车交接    R 重试"
	day_button.hide();night_button.hide()
	book_button.visible=stage in ["pickup","signed"] and not is_instance_valid(porter)
	day_button.text="N　潮汐船坞"+("　%d 枚"%dock_earnings if dock_earnings>0 else "　日班")
	night_button.text="M　冥河渡客"+("　%d 枚"%night_earnings if night_earnings>0 else "　夜班")
	if stage=="drive": controls.text="W / S 油门与刹车    A / D 转向    空格 跳    绑带绷紧时点左键    E 交接"
	if stage=="crane": controls.text="A D 移吊车    观察风带和货影    空格脱钩 · 瞄准绿垫中心"
	var state:=""
	info.visible=stage in ["pickup","drive"]
	tag.hide()
	var serving:bool=is_instance_valid(inn_potter) and inn_potter.service_view>=0. and not inn_potter.driver_left
	var breakfast_route:=returning_to_lodge()
	var breakfast_near:=breakfast_route and pos.distance_to(Map.LODGE)<22.
	if breakfast_route!=lodge_header:
		lodge_header=breakfast_route
		title.add_theme_stylebox_override("normal",road_paper if lodge_header else ordinary_title)
		title.add_theme_color_override("font_color",Color("#374a43") if lodge_header else Color("#fff3d8"))
		book_button.position=Vector2(1100,21) if lodge_header else Vector2(1027,109)
		book_button.size=Vector2(156,35) if lodge_header else Vector2(229,39)
	title.visible=not serving
	controls.visible=not serving and not breakfast_near and (not breakfast_route or absf(speed)<.35)
	if receipt_on_paper!=serving:
		receipt_on_paper=serving
		port_caption.add_theme_stylebox_override("normal",road_paper if serving else caption_style)
		port_caption.add_theme_color_override("font_color",Color("#344c44") if serving else Color.WHITE)
		port_caption.position.y=20. if serving else 543.
	if serving or breakfast_near:
		port_caption.custom_minimum_size.x=0.
		port_caption.reset_size()
		port_caption.position.x=24. if serving else (get_viewport().get_visible_rect().size.x-port_caption.size.x)*.5
	else:
		port_caption.custom_minimum_size.x=760.
		port_caption.position.x=260.
	if serving:
		info.hide()
		var speaking:bool=inn_potter.service_view>=2.0 and inn_potter.service_view<6.75
		port_caption.position.y=555. if speaking else 20.
		if speaking:
			port_caption.text="窑工：昨晚船上说好给你留个碗，瞧，还热着呢。"
			port_caption.show()
		book_button.hide()
		return
	if breakfast_route:
		info.hide()
		controls.text="W S 驾驶　 A D 转向　 E 停车交接"
		title.text="送早餐到月桂客舍"
		return
	if bread_waiting and freight_route in [1,3] and stage=="pickup":
		title.text="月桂客舍早餐　/　"+zone
		var stop:=WIND_DOCK if freight_route==1 else Map.LODGE
		info.text="取东岸面包" if freight_route==1 else "给客舍送早餐"
		controls.text="W S 驾驶　 A D 转向　 E 停车交接　 P 委托簿"
		return
	match stage:
		"pickup","drive":
			var at:=target()
			var place:="神庙等着上酒，先去酒庄接货" if stage=="pickup" else ("侧院交酒" if at==Map.SIDE else "正阶交酒")
			if returning: place="集市取榻" if stage=="pickup" else "月桂客舍"
			if wind_job: place="客舍取风" if stage=="pickup" else "西风灯塔"
			info.text=place if stage=="pickup" or rear().distance_to(at)<24 else ("回程到月桂客舍，途中可在静风亭歇脚" if returning else "送往红顶神庙 · 正阶或侧院签收")
			if wind_job and stage=="drive" and rear().distance_to(at)>=24: info.text="前往灯塔 · 石堤金门内借风可赚 22 枚，消耗 15 点余风"
			if stage=="drive":
				state=load_state()
				var bend:=road_hint()
				if not bend.is_empty(): info.text+="　·　"+bend
			if wind_job and gate_passed and state=="": state="乘风赏金 +22"
			if in_reach(at):
				var action:="E 下车搬货" if stage=="pickup" else "E 挂钩卸货"
				state=action if absf(speed)<=0.65 and not airborne else "停稳后交接"
			elif returning and not wind_job and stage=="drive" and not rested and in_reach(Map.GROVE):
				state="静风亭 · 停稳按 E 歇脚"
			elif airborne and reserve>0: state="空格 · 再借一次风"
		"porter_load","porter_drop": state=porter.prompt()
		"crane": state=crane.hint
		"loading": state="正在装车"
		"unloading": state="正在签收"
		"rest": state="歇脚中 · 安眠恢复"
		"signed","rejected": return
	if by_mountain_exit():
		info.text="双弯山路　·　E 开车回山"
	if stage!="pickup" or rear().distance_to(target())<12:
		tag.set_balance(stage=="drive" and Catch.show_balance(load_offset.y/RAIL.y,catch_left,brace_time),load_offset.y/RAIL.y)
		tag.modulate.a=move_toward(tag.modulate.a,0.58 if stage=="drive" and state=="" else 1.0,0.12)
		var worker_rect:=Rect2()
		if is_instance_valid(porter):
			var soles:Vector2=cam.unproject_position(porter.courier.global_position)
			var crown:Vector2=cam.unproject_position(porter.courier.global_position+Vector3.UP*2.1)
			worker_rect=Rect2(soles,Vector2.ZERO).expand(crown).grow(22)
		tag.follow(cam,freight.global_position+Vector3.UP*1.5,condition_name()+" · "+condition_grade(),health,state,impact_time>0 or catch_left>0,worker_rect)

func _physics_process(dt:float)->void:
	if office.visible or board.visible:return
	clock+=dt
	traffic.tick(self,dt)
	if is_instance_valid(inn_potter) and inn_potter.worker.visible:inn_potter.pose(dt,pos)
	impact_time=maxf(0,impact_time-dt)
	if (spring.active and not spring.testing and spring.transfer<=0. and spring.turnaround<=0. and not spring.chart.visible) or (not spring.active and stage in ["pickup","drive"]):
		var gas:=float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))-float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
		var turn:=float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
		drive(dt,gas,turn)
		if not spring.active and freight_route==3 and bread_waiting and pos.distance_to(bread_checkpoint)>9.:file_postmarks()
		if stage=="drive": elapsed+=dt
	elif stage in ["porter_load","porter_drop"]:
		porter_time+=dt
		var axis:=Vector2(float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A)),float(Input.is_key_pressed(KEY_S))-float(Input.is_key_pressed(KEY_W)))
		porter.move(dt,axis)
	elif stage=="crane":
		var axis:=float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
		if crane.tick(dt,axis):
			quay_tip=6 if crane.gentle else 0
			warn_damage("硬地冲击",crane.damage)
			landing_note=("正中软垫" if crane.gentle else "偏心 %.1f 米 · 冲击 −%.1f" % [crane.alignment,crane.damage])+"\n"
			freight.rotation.z=0
			crane.queue_free()
			crane=null
			audio.play_cue("load" if quay_tip else "drop")
			audio.set_scene("yard")
			sign_order()
	elif stage=="rest":
		rest_time+=dt
		health=minf(100,health+6.0*dt)
		if rest_time>=2:
			rested=true
			stage="drive"
			audio.play_cue("snap")
	elif stage in ["loading","unloading"]:
		handoff+=dt
		var u:=clampf(handoff/duration,0,1)
		freight.global_position=carry_from.lerp(carry_to,smoothstep(0,1,u))+Vector3.UP*sin(u*PI)*0.7
		if u>=1:
			if stage=="loading":
				freight.reparent(truck,true)
				freight.position=Vector3(-0.9,1.10,0)
				freight.rotation=Vector3(0,PI/2,0)
				brace_time=0
				rope_grip=Catch.new()
				reset_slip()
				departure=pos
				departure_heading=heading
				landing_note=""
				stage="drive"
				audio.set_scene("road")
			else:
				sign_order()
				audio.set_scene("yard")
			audio.play_cue("load" if stage=="drive" else "win")
	if stage=="drive" and grade()==0: reject_order()
	update_pose(dt)
	if port_view>0 and (Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_S)):port_view=0.
	port_return_tick(dt)
	if bread_waiting and freight_route in [1,3] and not office.visible and not board.visible:
		var stop:=WIND_DOCK if freight_route==1 else Map.LODGE
		port_caption.visible=pos.distance_to(stop)<6.
		port_caption.text="E 停车接走东岸面包" if freight_route==1 else "E 停车交付客舍早餐"
	if freight_route==3 and not laurel_carried and pos.distance_to(Map.GROVE)<18.:
		port_caption.visible=true;port_caption.text="静风亭有新鲜月桂叶　·　停稳 E 顺取，客舍多付 2 枚"
	if can_board_at_road() and not board.visible and not office.visible:
		port_caption.text=(port_caption.text+"　·　" if port_caption.visible else "")+"Q 登上夜船";port_caption.show()
	if delivery_time>0:
		delivery_time=maxf(0,delivery_time-dt);port_caption.visible=true;port_caption.text=delivery_message
	update_ui()
	update_stations()
	spring.tick(dt)
	coast.tick(self,dt)
