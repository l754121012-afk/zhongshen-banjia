extends Node3D

signal left_dock(pay:int)
signal rent_requested
signal order_signed(result:int,pay:int,remaining:int,route:String)
const Catch:=preload("res://cargo_catch.gd")
var rope_grip:=Catch.new()
const Art=preload("res://workshop.gd")
const Bay=preload("res://tide_art.gd")
const Terrain=preload("res://zephyr_land.gd")
const Wind=preload("res://zephyr_weather.gd")
const Porter=preload("res://bay_porter.gd")
const Crane=preload("res://quay_crane.gd")
const FontBook=preload("res://harbour_fonts.gd")
const START_BAG:=Terrain.BANK+Vector2(-10.30,-.72)
const HOOD_COST:=12
const BURST_COST:=40.0
const FULL_ENOUGH:=80
var art:=Art.new()
var design:=Bay.new()
var land:=Terrain.new()
var audio=preload("res://sound.gd").new()
var wear:=preload("res://cargo_wear.gd").new()
var cam:=Camera3D.new()
var truck:Node3D
var freight:Node3D
var skin:Node3D
var cord:Node3D
var hood:Node3D
var vanes:Array[Node3D]=[]
var notes:Array[Node3D]=[]
var wisps:Array[Node3D]=[]
var wheels:Array[Node3D]=[]
var porter:Node3D
var crane:Node3D
var wind_job:=true
var returning:=false
var wallet:=0
var prior_level:=0
var season:=0
var bakery_moved:=false
var previous_receipt:=""
var bell_returned:=false
var chime_taken:=false
var bell_bonus:=0
var visit_archive:=false
var tracks:=preload("res://zephyr_wheels.gd").new()
var surface_id:=0
var route_meters:=0.
var sail_crossed:=false
var charter_branch:=false
var blessing:=false
var branch_spent:=false
var branch_mesh:Node3D
var shelter_read:=false
var route_events:=preload("res://zephyr_route.gd").new()
var bell_audio:=AudioStreamPlayer.new()
var cab_bell:Node3D
var mixer_clock:=0.
var frame_of_mind:=0.
var rented:=false
var stage:="offer"
var pos:=Terrain.BANK
var heading:=0.0
var chassis:=preload("res://road_chassis.gd").new()
var speed:=0.0
var altitude:=0.0
var vy:=0.0
var airborne:=false
var burst_used:=false
var air_start:=0.0
var pitch:=0.0
var roll:=0.0
var cargo_shift:=0.0
var correction:=0.0
var brace_distance:=0.0
var rail_contact:=false
var charge:=24.0
var health:=100.0
var time:=0.0
var road_card:=preload("res://route_cab_card.gd").new()
var recall_until:=-1.
var drive_time:=0.0
var phase_time:=0.0
var cooldown:=0.0
var current_gain:=0.0
var collector_x:=[3.0,54.0]
var released:=0
var lost_valley:=false
var stone_lane:=false
var bridge_cleared:=false
var crossing:=false
var cart_hits:=0
var safely_passed:=false
var voluntary_low:=false
const OFFER_LINES := [
	"米拉：「我摇了一早上才吊起一袋麦。再这么磨下去，伊娅该连我一块儿送进炉子了。」",
	"米拉：「我就爱走石巷。多颠两下怕什么？留给烤炉的风能多出一截。」",
	"伊娅的字条：八成风就够开炉。每留两成，我添五枚。账在纸背，别弄丢了。",
	"泽费罗斯封记：半空再拍一下袋口，可把风借给车轮。"
]
const OFFER_NEXT := ["问哪条路好走","看伊娅的字条","看风囊封记","再问米拉"]
var talk_step:=-1
var offer_details:=false
var notify_text:=""
var notify_time:=0.0
var signed_level:=0
var gross:=0
var rate_tip:=0
var pad_tip:=0
var decline:=0
var assessed:=false
var approach:=Vector2.ZERO
var loaded_from:=Vector3.ZERO
var posed:=false
var view_heading:=0.0
var camera_focus:=Vector3.ZERO
var bay_font:=FontBook.body()
var bag_tag:=Label.new()
var title:=Label.new()
var objective:=Label.new()
var action:=Label.new()
var guide:=Label.new()
var statement:=Label.new()
var seal:=Label.new()
var punch:=0.0
var source_spout:Node3D
var hear_wind:=AudioStreamPlayer.new()
var breath:=AudioStreamPlayer.new()
var miller_tag:Label3D
var bakery_posting:Label3D
var baker_tag:Label3D
var mill_feed:=preload("res://zephyr_feed_hose.gd").new()
var work_sounds:=preload("res://mill_work_sound.gd").new()
var sun:=DirectionalLight3D.new()
var eye_env:=Environment.new()

var visit_pos:=Vector2.ZERO
var chart:=preload("res://zephyr_chart.gd").new()
var compass:Node3D
var needle:Node3D
var compass_dest:=Terrain.MILL_PORT
var compass_title:=""
var ticket:=preload("res://zephyr_ticket.gd").new()
var visitor:Node3D
var passenger:Node3D
var catch_window:=0.
var slide_side:=0.
var shoe_buckle:Node3D
var cargo_visual:=0.
var balance:=Control.new()
var walked_bakery:=false
var visit_speaker:Node3D
var visits_to_miller:=0
var visits_to_baker:=0
var miller_face:=preload("res://speaker_pose.gd").new()
var baker_face:=preload("res://speaker_pose.gd").new()
var talk_started_at:=-10.0
var offer_line_at:=-20.0
var reading_offer:=false
var reading_bakery_note:=false
var turned_to_listen:=0.0
const MILL_TALK_VIEW:=Vector3(-2.15,.38,1.18)
const OVEN_TALK_VIEW:=Vector3(-1.88,.34,-1.28)

func _ready()->void:
	time=fposmod(season*2.37,Wind.PERIOD)
	land.bakery_vacant=bakery_moved
	add_child(land);add_child(audio);add_child(cam);cam.current=true;cam.fov=54
	const Daylight:=preload("res://island_daylight.gd")
	Daylight.install(sun,eye_env,Daylight.MILL_BEARING)
	eye_env.tonemap_mode=Environment.TONE_MAPPER_ACES
	eye_env.tonemap_exposure=.86
	var compatibility:=RenderingServer.get_current_rendering_method()=="gl_compatibility"
	eye_env.adjustment_contrast=1.045
	eye_env.adjustment_saturation=1.025
	eye_env.ambient_light_color=Color("#b2c4df")
	eye_env.ambient_light_energy=.29 if compatibility else .40
	eye_env.fog_sky_affect=.14
	eye_env.fog_aerial_perspective=.25
	sun.rotation_degrees=Vector3(-28.,-148.,0.)
	sun.light_energy=.94 if compatibility else 1.38
	sun.light_color=Color("#ffe2b6")
	cam.environment=eye_env
	add_child(sun)
	truck=art.truck(self);freight=art.group(self,land.surface(START_BAG)+Vector3.UP*.10)
	skin=art.sack(freight)
	build_rig();tracks.build(self)
	compass=art.group(truck,Vector3(1.87,2.73,0))
	art.cyl(compass,Vector3.DOWN*.057,.168,.19,.080,"#806746",16)
	var tray:=art.cyl(compass,Vector3.ZERO,.25,.30,.09,"#947446",16)
	art.cyl(compass,Vector3.UP*.058,.249,.249,.025,"#456563",16)
	art.ring(compass,Vector3.UP*.081,.261,.029,"#d2b37e")
	needle=art.group(compass,Vector3.UP*.107)
	var pointer:=art.ball(needle,Vector3(.16,0,0),Vector3(.38,.044,.10),"#efcb85",true)
	art.ball(needle,Vector3(-.10,0,0),Vector3(.22,.042,.07),"#c7775b",true)
	passenger=art.courier(truck);land.people.costume(passenger,"miller")
	passenger.position=Vector3(1.84,1.27,-.52);passenger.scale=Vector3.ONE*.61;passenger.rotation.y=1.25
	passenger.get_node("ArmL").rotation.x=-.82;passenger.get_node("ArmR").rotation.x=-.65;passenger.hide()
	add_child(mill_feed);mill_feed.build(land.tower_root)
	land.miller.visible=prior_level>0
	shoe_buckle=art.group(truck)
	art.ring(shoe_buckle,Vector3.ZERO,.18,.042,Bay.BRASS).rotation.x=PI/2;shoe_buckle.hide()
	branch_mesh=art.group(freight,Vector3(.0,.85,-.50))
	for j in 7:
		var leaf:=art.ball(branch_mesh,Vector3((j-3)*.085,.05*sin(j*.6),0),Vector3(.18,.07,.06),"#a9c48c",true)
		leaf.rotation.z=(.48 if j%2 else -.42)
	branch_mesh.visible=charter_branch;blessing=charter_branch
	add_child(route_events);route_events.build(land)
	cab_bell=preload("res://zephyr_route.gd").bell_shape(truck);cab_bell.position=Vector3(-2.45,1.86,.79);cab_bell.scale=Vector3.ONE*.58;cab_bell.visible=bell_returned
	for voice:AudioStreamPlayer in [hear_wind,breath,bell_audio]:add_child(voice)
	var wind_bed:=preload("res://audio/zephyr_grove.wav").duplicate() as AudioStreamWAV
	wind_bed.loop_mode=AudioStreamWAV.LOOP_FORWARD;wind_bed.loop_end=roundi(wind_bed.get_length()*wind_bed.mix_rate)
	hear_wind.stream=wind_bed;hear_wind.volume_db=-24;hear_wind.play()
	breath.stream=preload("res://audio/zephyr_release.wav");breath.volume_db=-8
	bell_audio.stream=preload("res://audio/zephyr_chime.wav");bell_audio.volume_db=-8
	add_child(work_sounds)
	if not land.harbour_end:work_sounds.build(land)
	for n:Node3D in get_tree().get_nodes_in_group("wheels"):
		if truck.is_ancestor_of(n):wheels.append(n)
	land.label(land.apprentice,Vector3.UP*2.15,"磨坊主　米拉",.009)
	miller_tag=land.label(land.miller,Vector3.UP*2.3,"磨坊主　米拉",.008)
	baker_tag=land.label(land.people.baker,Vector3.UP*2.36,"面包师　伊娅",.008)
	land.label(land,land.surface(Vector2(29,-6.4))+Vector3.UP*2.4,"风过时 · 当心溜车",.010)
	land.label(land,land.surface(Vector2(47,-5.15))+Vector3.UP*3.0,"石巷 ←　　 断桥 →",.012)
	land.label(land,land.surface(Vector2(64,18.1))+Vector3.UP*3.2,"旧磨沟　·　回流采风",.012)
	land.label(land,land.surface(Vector2(15,5.2))+Vector3.UP*2.04,"西风廊　·　行驶纳风",.012)
	if bakery_moved:
		land.people.baker.hide();land.people.oven.hide();land.people.bread_tray.hide()
		bakery_posting=land.label(land.bake_root,Vector3(-2.28,2.15,.3),"伊娅已经搬到潮汐船坞",.009)
	land.apply_result(prior_level,true)
	miller_face.bind(land.miller,.71);baker_face.bind(land.people.baker,1.38)
	build_interface();audio.set_scene("yard")
	altitude=land.ground(pos);update_truck(0,0);draw_camera(1);update_cargo(0);update_ui()
	if roadside:arrive_from_road()
signal mill_run_saved(state:Dictionary)
var mill_run:Dictionary={}
var resume_loan:=false
var borrowed_truck:=false
var last_road_snapshot:=Vector2.INF
signal vane_tested
var orchard_clue:=false
var tools_returned:=false
var vane_read:=false
var vane_turn:=-1.
var vane_look_until:=-1.
var vane_stance:=Vector2.ZERO
var vane_facing:=0.
var inspector_spanner:Node3D
var test_wheel:Node3D
const TEST_STAND:=Vector2(89.,-7.4)
func at_test_stand()->bool:
	return roadside and stage=="visit" and visit_pos.distance_to(TEST_STAND)<1.8
signal approach_saved(state:Dictionary)
var rolling_arrival:=false
var approach_record:Dictionary={}
var approach_stamp:=Vector2.ZERO
const LANE_MOUTH:=Vector2(79.,-15.4)
const LANE_PARK:=Vector2(93.,-.4)
var roadside:=false
var roadside_loaded:=false
var parked_bell:Node3D
const ROAD_GATE:=Vector2(90.,-3.4)

func arrive_from_road()->void:
	pos=Vector2(93.0,-.4)
	heading=PI;altitude=land.ground(pos);update_truck(0.,0.)
	freight.hide()
	if roadside_loaded:
		parked_bell=preload("res://bell_cast.gd").new()
		truck.add_child(parked_bell);parked_bell.position=Vector3(-1.42,1.27,0)
	var signpost:=preload("res://mill_road_sign.gd").new()
	add_child(signpost);signpost.position=land.surface(ROAD_GATE+Vector2(-2.85,1.5))
	signpost.make("铜钟双弯","停车场")
	var stand:=preload("res://mill_road_sign.gd").wind_tester(self,art,land.surface(TEST_STAND))
	test_wheel=stand.get_node("Head/Rotor")
	signed_level=prior_level;visit_archive=true;begin_visit()
	if tools_returned:
		var belt:=preload("res://orchard_tool_roll.gd").make_roll(art,visitor)
		belt.position=Vector3(-.29,.70,-.09);belt.scale=Vector3.ONE*.76;belt.rotation.y=1.2
		inspector_spanner=art.group(visitor.get_node("ArmR"),Vector3(0,-.58,.05))
		art.beam(inspector_spanner,Vector3.ZERO,Vector3(0,-.25,0),.033,"#968f78")
		for side:float in [-1.,1.]:
			art.beam(inspector_spanner,Vector3(0,-.24,0),Vector3(side*.061,-.29,0),.025,"#d2be8e")
			art.beam(inspector_spanner,Vector3(side*.061,-.29,0),Vector3(side*.058,-.35,0),.023,"#d2be8e")
		inspector_spanner.hide()
	if can_visit(ROAD_GATE):
		visit_pos=ROAD_GATE;visitor.position=land.surface(visit_pos)
	draw_camera(1.);update_ui()
	if resume_loan and not mill_run.is_empty():start_road_order()
	elif rolling_arrival and not approach_record.get("parked",false):
		enter("mill_lane");visitor.hide()
		pos=approach_record.get("pos",LANE_MOUTH)
		heading=approach_record.get("heading",-LANE_MOUTH.direction_to(LANE_PARK).angle())
		view_heading=heading;altitude=land.ground(pos);approach_stamp=pos
		update_truck(0.,0.);posed=false;draw_camera(1.);update_ui()

func take_mill_road()->void:
	if not rolling_arrival or borrowed_truck or stage!="visit" or visit_pos.distance_to(ROAD_GATE)>=1.65:return
	if visit_speaker!=null or vane_turn>=0.:return
	visitor.hide();speed=0.;pos=LANE_PARK
	heading=-LANE_PARK.direction_to(LANE_MOUTH).angle()
	altitude=land.ground(pos);view_heading=heading;approach_stamp=pos
	enter("mill_lane");update_truck(0.,0.);posed=false;draw_camera(1.);update_ui()
	approach_saved.emit({"pos":pos,"heading":heading})

func drive_mill_lane(dt:float,gas:float,steer:float)->void:
	var before:=pos
	speed=move_toward(speed,gas*(7.8 if gas>0. else 2.7),dt*(6. if gas*speed<0. else 3.8))
	heading-=steer*clampf(speed,-4.,4.)*.28*dt
	var next:=pos+forward_dir()*speed*dt
	if land.valid(next):pos=next
	else:speed=0.
	altitude=land.ground(pos);update_truck(dt,steer)
	if pos.distance_to(approach_stamp)>2.5:
		approach_stamp=pos;approach_saved.emit({"pos":pos,"heading":heading})
	if before.x>=LANE_MOUTH.x-1.5 and pos.x<LANE_MOUTH.x-1.5 and absf(pos.y-LANE_MOUTH.y)<4.:
		left_dock.emit(0)

func park_at_mill()->void:
	if pos.distance_to(LANE_PARK)>4.8 or absf(speed)>1.6:return
	speed=0.;pos=LANE_PARK;heading=PI;altitude=land.ground(pos);update_truck(0.,0.)
	begin_visit();visit_pos=ROAD_GATE;visitor.position=land.surface(visit_pos)
	approach_saved.emit({"parked":true})

func start_road_order()->void:
	borrow_mill_truck()
	if not mill_run.is_empty():
		rented=mill_run.get("rented",false)
		if mill_run.get("stage","offer")=="drive":
			retry_from_bank()
			for field in ROAD_FIELDS:
				if mill_run.has(field):set(field,mill_run[field])
			altitude=land.ground_for_wheels(pos,float(mill_run.get("altitude",land.ground(pos))))
			view_heading=heading;update_truck(0.,0.)
		hood.visible=rented;update_cargo(0.);draw_camera(1.);update_ui()

const ROAD_FIELDS:=["pos","heading","altitude","health","charge","chime_taken","branch_spent","blessing","collector_x","released","lost_valley","stone_lane","bridge_cleared","cart_hits","safely_passed","sail_crossed","rented"]

func _notification(what:int)->void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST and stage=="mill_lane":approach_saved.emit({"pos":pos,"heading":heading})
	if what==NOTIFICATION_WM_CLOSE_REQUEST and borrowed_truck:save_mill_work()

func save_mill_work()->void:
	if not borrowed_truck or assessed:return
	var state:={"stage":"drive" if stage in ["drive","crane"] else "offer","rented":rented}
	if state.stage=="drive":
		for field in ROAD_FIELDS:state[field]=get(field)
	last_road_snapshot=pos;mill_run_saved.emit(state)

func borrow_mill_truck()->void:
	borrowed_truck=true
	var parked:=art.truck(self)
	parked.transform=truck.transform
	if parked_bell:parked_bell.reparent(parked,true)
	visitor.hide();visit_speaker=null;reading_bakery_note=false;visit_archive=false
	freight.show();pos=Terrain.BANK;heading=0.;view_heading=0.;altitude=land.ground(pos)
	signed_level=0;enter("offer");posed=false;update_truck(0.,0.);draw_camera(1.);update_ui()

func build_rig()->void:
	cord=art.group(freight)
	for side in [-1,1]:
		var pivot:=art.group(cord,Vector3(.08,1.18,side*.18))
		var tail:=art.box(pivot,Vector3(-.32,-.07,0),Vector3(.72,.105,.09),Bay.BLUE)
		tail.rotation.z=.12
		vanes.append(pivot)
	hood=art.group(freight,Vector3(.02,.97,-.37))
	var tube:=art.cyl(hood,Vector3.ZERO,.22,.41,.55,Bay.BRASS,12);tube.rotation.x=PI/2
	var rim:=art.ring(hood,Vector3(0,0,-.28),.40,.045,Bay.INK);rim.rotation.x=PI/2
	hood.hide()
	for i in 12:
		var n:=art.ball(self,Vector3.ZERO,Vector3(.66,.055,.12),"#e9d7a4",true);n.hide();wisps.append(n)
	for i in 4:
		var n:=art.ring(self,Vector3.ZERO,.45,.032,Bay.SIGNAL);n.rotation.x=PI/2;n.hide();notes.append(n)
func label_style(l:Label,size:int,tint:String,bg:String)->void:
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	l.add_theme_font_override("font",bay_font);l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",Color(tint))
	var style:=StyleBoxFlat.new();style.bg_color=Color(bg);style.set_corner_radius_all(7)
	style.content_margin_left=13;style.content_margin_right=13;style.content_margin_top=6;style.content_margin_bottom=6
	l.add_theme_stylebox_override("normal",style)
func build_interface()->void:
	var layer:=CanvasLayer.new();add_child(layer)
	for l in [title,objective,guide,action,statement,bag_tag,seal]:layer.add_child(l);label_style(l,17,"#f8edcf","#1e3942ed")
	layer.add_child(ticket);layer.add_child(chart);chart.pinned.connect(mark_map);layer.add_child(balance);balance.size=Vector2(103,9);balance.mouse_filter=Control.MOUSE_FILTER_IGNORE;balance.draw.connect(draw_balance);balance.hide()
	title.add_theme_font_size_override("font_size",23);title.position=Vector2(24,20);objective.position=Vector2(24,69)
	guide.position=Vector2(24,653)
	preload("res://route_action_hint.gd").bind(guide)
	preload("res://harbour_speech.gd").bind(action)
	action.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	statement.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;statement.position=Vector2(345,124);statement.custom_minimum_size.x=590;statement.hide()
	seal.position=Vector2(1024,20);seal.add_theme_font_size_override("font_size",16)
	bag_tag.add_theme_font_size_override("font_size",15)
	for label in [title,objective,guide,action,bag_tag]:
		road_card.dress(label,"title" if label==title else ("action" if label==action else "note"))
func wind_units()->int:return floori(clampf(charge+.00001,0.,100.))
func mark_map(p:Vector2,caption:String)->void:
	compass_dest=p;compass_title=caption;audio.play_cue("page")
func draw_balance()->void:
	var span:=balance.size.x
	balance.draw_rect(Rect2(0,1,span,7),Color("#233e40"))
	for band:Array in [[0.,.20,"#b7775a"],[.20,.60,"#72978a"],[.80,.20,"#b7775a"]]:
		balance.draw_rect(Rect2(span*float(band[0])+1,3,span*float(band[1])-2,3),Color(band[2]))
	var x:=span*(.5+.49*cargo_shift/.68)
	balance.draw_rect(Rect2(x-1.9,0,3.8,9),Color("#ffdf98"))

func tell(words:String,seconds:=2.2)->void:
	reading_offer=false;reading_bakery_note=false;notify_text=words;notify_time=seconds
func enter(next:String)->void:
	reading_offer=false;reading_bakery_note=false;stage=next;phase_time=0
func forward_dir()->Vector2:return Vector2(cos(heading),-sin(heading))
func set_rented(accepted:bool,available:int)->void:
	wallet=available
	if not accepted:tell("导风罩租金 12 枚 · 普通风囊也可接单");audio.play_cue("warn");return
	rented=true;hood.show();tell("已装导风罩 · 斜着驶过风口也能采风")
func begin_load()->void:
	visit_archive=false
	land.apply_result(0,true)
	porter=Porter.new();add_child(porter);porter.begin(self,true,Vector2.ZERO);enter("load")
	notify_time=0.
func do_use()->void:
	if stage=="mill_lane":park_at_mill();return
	if roadside and stage=="visit" and visit_pos.distance_to(ROAD_GATE)<1.65:
		left_dock.emit(0);return
	if at_test_stand():
		if prior_level>0:
			tell("米拉：「你瞧，连轴上的油都甩到我围裙上了。这回你信我没偷懒了吧？」",4.)
		elif vane_turn<0.:
			var side:Vector2=visit_pos-TEST_STAND
			if side.length_squared()<.001:side=Vector2.DOWN
			side=side.normalized()
			var right:=Vector2(-side.y,side.x)
			vane_stance=TEST_STAND+side*.43-right*.32
			vane_facing=atan2(-side.x,-side.y)
			vane_turn=0.;vane_look_until=time+5.4
			tell("扳手正合口。轴帽没松，叶片一推就转。" if tools_returned else "手指轻轻一推，四片叶子就转了起来。",2.)
		return
	match stage:
		"offer":begin_load()
		"load":
			if porter.use():
				loaded_from=freight.global_position;porter.queue_free();porter=null;enter("strap");audio.play_cue("load")
		"drive":
			if pos.distance_to(Terrain.MILL_PORT)<6.8:
				if absf(speed)>1.9 or airborne:tell("减速停在金圈旁，再交接风囊");return
				speed=0;land.miller.show();passenger.hide();enter("crane");crane=Crane.new();crane.local_weather=winch_wind;add_child(crane);crane.begin(self,Terrain.PAD);audio.set_scene("yard");audio.play_cue("page")
			elif pos.distance_to(Terrain.BANK+Vector2(25.5,-1.4))<5.4 and absf(speed)<2.3:
				tell("祭司：「泽费罗斯带回春天。摘一枝吧，愿它替风囊挡一次磕碰。」",3.6);audio.play_cue("page")
			elif pos.distance_to(Vector2(65,16.1))<5.4 and absf(speed)<2.3:
				tell("旧磨坊刻字：「向海留一道口，低处也有顺风。」",3.0);audio.play_cue("page")
			else:tell("把风囊送到坡顶大风车的金色进风座",1.35)
		"visit":
			if can_talk_to(land.miller):
				visit_chat(land.miller)
			elif can_talk_to(land.people.baker):
				if bakery_moved:
					if not reading_bakery_note:
						tell("门上的字条　　面粉请送蓝棚。——伊娅");reading_bakery_note=true
					return
				walked_bakery=true;visit_chat(land.people.baker)
			else:tell("靠近磨坊主或蓝窗面包房可以交谈")
		"signed":
			if not wind_job or phase_time>=.65:left_dock.emit(gross)
		"broken":retry_from_bank()
func jump()->void:
	if stage!="drive":return
	if not airborne:
		airborne=true;vy=4.85;air_start=altitude;burst_used=false;audio.play_cue("land");return
	if burst_used:return
	if charge<BURST_COST:tell("风囊太瘪 · 谷底还有一道采风廊");return
	charge-=BURST_COST;released+=1;burst_used=true;punch=1.0
	vy=maxf(vy,1.55)+5.35;speed=minf(16.5,maxf(8.3,speed)+2.25)
	land.pulse(pos);audio.play_cue("wind")
	if breath.stream!=null:breath.play()
	tell("借西风　−40　·　树叶翻银",1.2)
func _input(e:InputEvent)->void:
	if chart.visible or stage!="drive" or not e is InputEventMouseButton:return
	if e.button_index==MOUSE_BUTTON_LEFT and e.pressed and rope_grip.available(cargo_shift/.68,speed,catch_window,correction):
		rope_grip.take();correction=Catch.DURATION;catch_window=0.;audio.play_cue("grab")
func _unhandled_key_input(e:InputEvent)->void:
	if not e is InputEventKey or not e.pressed or e.echo:return
	if chart.visible:
		if e.keycode in [KEY_M,KEY_ESCAPE]:chart.hide()
		get_viewport().set_input_as_handled();return
	match e.keycode:
		KEY_F1:
			if stage=="offer":
				offer_details=not offer_details;reading_offer=false;notify_time=0.;update_ui();get_viewport().set_input_as_handled()
			elif stage=="drive":
				recall_until=time+6.5;update_ui();get_viewport().set_input_as_handled()
		KEY_M:
			if stage in ["offer","load","drive"]:chart.open(self);audio.play_cue("page")
		KEY_E:do_use()
		KEY_F:take_mill_road()
		KEY_B:
			if stage=="offer" and not rented:rent_requested.emit()
		KEY_Q:
			if roadside and stage=="visit" and not borrowed_truck and (visit_speaker==land.miller or (at_test_stand() and vane_read and vane_turn<0. and prior_level==0)):
				start_road_order();save_mill_work()
			elif stage=="load" and is_instance_valid(porter):porter.rotate_load()
			elif stage=="offer":
				if time-offer_line_at<2.6:return
				offer_line_at=time
				talk_step=(talk_step+1)%OFFER_LINES.size()
				tell(OFFER_LINES[talk_step]);reading_offer=true
		KEY_SPACE:
			if stage=="crane":crane.release()
			else:jump()
		KEY_TAB:
			if stage=="signed":ticket.hide();visit_archive=false;begin_visit()
			elif stage=="offer" and prior_level>0 and not borrowed_truck:
				visit_archive=true;signed_level=prior_level;begin_visit()
			elif stage=="visit":
				if roadside:return
				visitor.hide();visit_speaker=null;notify_time=0.
				miller_face.perform(1.,time,Vector2.ZERO,.35,false)
				baker_face.perform(1.,time,Vector2.ZERO,.56,false)
				if visit_archive:enter("offer");visit_archive=false;signed_level=0
				else:ticket.set_receipt(self);enter("signed")
		KEY_R:
			if stage=="broken":retry_from_bank()
		KEY_ESCAPE:
			left_dock.emit(gross if assessed else 0)
	get_viewport().set_input_as_handled()

func winch_wind(axis:Vector3,pad:Vector3)->Vector3:
	var place:=Vector2(pad.x,pad.z)
	var phase:=fposmod(time-place.dot(Wind.FLOW)/10.,Wind.PERIOD)
	var force:=Vector2(axis.x,axis.z).dot(Wind.FLOW)*6.15
	var pressure:=Wind.pressure(place,time)
	var wait_time:=0. if pressure>.10 else (Wind.PERIOD-phase+.22 if phase>4.8 else .22-phase)
	return Vector3(force*pressure,wait_time,force)

func clear(p:Vector2)->bool:
	var side:=forward_dir().orthogonal()
	for x in [-2.34,0.,2.23]:
		for z in [-1.02,0.,1.02]:
			if not land.valid(p+forward_dir()*float(x)+side*float(z)):return false
	return true
func hurt(amount:float,reason:String)->void:
	if cooldown>0 or amount<=0:return
	if blessing and amount>4.:
		blessing=false;branch_spent=true;branch_mesh.hide();amount=maxf(0.,amount-9.);bell_audio.play()
		reason="丰收枝护住风囊 · "+reason
	cooldown=1.25;health=maxf(0,health-amount);audio.play_cue("bonk");tell(reason+" · 囊体 −%d"%roundi(amount),1.8)
	if health<30:enter("broken");speed=0;statement.show();statement.text="风囊破裂，米拉收不到风\n\nR 从风坊带货重运　　Esc "+("回双弯" if roadside else "返回港口")
func retry_from_bank()->void:
	health=100;charge=24;speed=0;vy=0;airborne=false;pos=Terrain.BANK;heading=0;altitude=land.ground(pos);view_heading=0
	blessing=charter_branch;branch_spent=false;branch_mesh.visible=charter_branch;chime_taken=false;cab_bell.visible=bell_returned;sail_crossed=false;collector_x=[3.,54.];released=0;lost_valley=false;bridge_cleared=false;crossing=false;stone_lane=false;cart_hits=0;safely_passed=false;cargo_shift=0;brace_distance=0;rail_contact=false;drive_time=0;cooldown=0
	rope_grip=Catch.new();correction=0.
	catch_window=0.;slide_side=0.;land.miller.hide();passenger.show()
	if freight.get_parent()!=truck:freight.reparent(truck,false)
	freight.position=Vector3(-.94,1.10,0);freight.rotation=Vector3.ZERO;statement.hide();enter("drive");audio.set_scene("road");tell("风坊已换上备用风囊");posed=false
func draw_charge(before:Vector2,dt:float)->void:
	current_gain=0
	var lane:=-1
	if pos.x>=3 and pos.x<=23.5 and absf(pos.y-1)<4.7:lane=0
	elif pos.x>=54 and pos.x<=81 and pos.y>=8.1 and pos.y<=18.6 and altitude<5.3:lane=1
	if lane<0 or airborne:return
	var previous:float=collector_x[lane]
	var meters:=maxf(0.0,pos.x-maxf(before.x,previous))
	collector_x[lane]=maxf(previous,pos.x)
	if meters<=0 or absf(speed)<.8:return
	# The brass scoop faces across the truck. A rental flares its acceptance cone.
	var catch:=(-forward_dir().orthogonal()).dot(Wind.FLOW)
	if catch<(cos(deg_to_rad(76.)) if rented else cos(deg_to_rad(37.))):return
	var flow:=Wind.breeze(pos,time)
	var gain:=meters*(6.2 if lane==0 else 4.45)*(.69+.38*flow)*(1.08 if rented else 1.0)
	var last:=charge;charge=minf(100.,charge+gain);current_gain=(charge-last)/dt
	if last<80 and charge>=80:audio.play_cue("snap");tell("袋绳绷紧 · 这阵风已经够开面包炉",1.6)

func drive(dt:float,gas:float,turn:float)->void:
	drive_time+=dt;var before:=pos
	surface_id=land.surface_kind(pos,altitude)
	var top:float=[12.1,10.75,9.9,12.1][surface_id]
	var gradient:=land.ground_for_wheels(pos+forward_dir()*.9,altitude)-land.ground_for_wheels(pos-forward_dir()*.9,altitude)
	if not airborne and surface_id!=3:top-=clampf(gradient*.56,-.8,.95)
	var loose:=1. if surface_id==2 else (.42 if surface_id==1 else 0.)
	speed=chassis.accelerate(dt,speed,gas,top,4.2,0. if airborne else gradient*.32,loose)
	heading=wrapf(heading-chassis.steer(dt,turn,speed)*dt*(1.20 if not airborne else .65),-PI,PI)
	var gust:=Wind.pressure(pos,time)
	var exposed:=1.-smoothstep(10,20,-pos.y)
	var move:=chassis.roll(dt,forward_dir(),speed,loose,airborne)*dt+Wind.FLOW*(gust*exposed*minf(absf(speed)*.022,.22)*dt)
	var next:=pos+move
	if clear(next):pos=next
	else:
		if clear(Vector2(next.x,pos.y)):pos.x=next.x
		elif clear(Vector2(pos.x,next.y)):pos.y=next.y
		if absf(speed)>4.5:hurt(3.+absf(speed)*.73,"撞到石垣")
		speed=move_toward(speed,0,dt*28)
	var travelled:=before.distance_to(pos);route_meters+=travelled
	if pos.distance_to(land.front_cart_pos)<2.32 and (absf(speed)>2.8 or absf(land.front_cart_speed)>2.8) and not airborne and cooldown<=0:
		cart_hits+=1;hurt(8.0+absf(speed)*.75,"迎面被空货车撞到");speed*=.47
	if pos.x>33 and cart_hits==0 and not safely_passed:safely_passed=true
	var ground_y:=land.ground_for_wheels(pos,altitude)
	if not airborne and altitude-ground_y>.52:airborne=true;vy=0;burst_used=false;air_start=altitude
	if airborne:
		var old:=altitude;vy-=13.*dt;altitude+=vy*dt
		if vy<=0 and altitude<=ground_y and old>=ground_y-.50:
			if vy< -10.9:hurt(minf(18.,(-vy-8.)*1.27),"落进磨沟")
			airborne=false;altitude=ground_y;vy=0
		elif altitude<land.ground(pos):altitude=land.ground(pos);airborne=false;vy=0
	else:altitude=ground_y
	if pos.x>57 and pos.x<60.7 and absf(pos.y)<3.1 and altitude>5.8:crossing=true
	if crossing and pos.x>72.6 and absf(pos.y)<3.15 and altitude>=6.0 and not lost_valley:bridge_cleared=true
	if pos.x>54 and pos.x<79 and altitude<2.6:
		if not lost_valley:tell("旧磨沟 · 顺青铜风口驶出，可把风补回",2.3)
		lost_valley=true
	if pos.x>56 and pos.x<77 and pos.y< -14.5:stone_lane=true
	if not blessing and not branch_spent and pos.distance_to(preload("res://zephyr_coast.gd").SHRINE)<3.45:
		blessing=true;branch_mesh.show();bell_audio.play();tell("西风小祠 · 丰收枝替你抵消一次撞击，至多 9 点",3.0)
	if airborne and not bell_returned and not chime_taken and route_events.can_hear(pos,altitude):
		chime_taken=true;cab_bell.show();bell_audio.play();tell("接住失落的风铃 · 送还港口赏 12 枚",2.75)
	if route_events.touches_sail(before,pos) and not sail_crossed:
		sail_crossed=true
		if absf(speed)>5.4:
			hurt(5.+absf(speed)*.30,"风未掀帆，帆布擦过车顶");speed*=.64
		else:tell("慢行穿过晒帆 · 风囊无损",1.65)
	draw_charge(before,dt)
	var slide:=turn*speed*absf(speed)*-.0030+gust*exposed*absf(speed)*.0028
	catch_window=maxf(0.,catch_window-dt)
	if absf(slide)<.15 or signf(slide)!=slide_side:
		slide_side=0.
	if slide_side==0 and absf(speed)>.5 and Catch.reaches_rail(.68-cargo_shift*signf(slide),absf(slide),0.,.11):
		slide_side=signf(slide);catch_window=Catch.WINDOW
	cargo_shift=clampf(cargo_shift-turn*speed*absf(speed)*dt*.0030+gust*exposed*absf(speed)*.0028*dt,-.68,.68)
	if correction>0:
		cargo_shift=move_toward(cargo_shift,0,Catch.grip_step(minf(correction,dt)))
		correction=maxf(0.,correction-dt)
	if absf(cargo_shift)>.666 and absf(speed)>7 and not rail_contact:
		rail_contact=true;hurt(2.4,"风囊碰上车帮")
	if absf(cargo_shift)<.48:rail_contact=false
	if rope_grip.tick(cargo_shift/.68,speed,catch_window,correction,travelled):audio.play_cue("buckle")
	update_truck(dt,turn);tracks.update(dt,travelled,surface_id)
func update_truck(dt:float,turn:float)->void:
	var dir:=forward_dir()
	var fore:=land.ground_for_wheels(pos+dir*.66,altitude)
	var aft:=land.ground_for_wheels(pos-dir*.66,altitude)
	var side:=dir.orthogonal()
	var slope:=clampf(atan2(fore-aft,1.32),-.35,.35)
	var bank:=clampf(atan2(land.ground_for_wheels(pos+side*.6,altitude)-land.ground_for_wheels(pos-side*.6,altitude),1.2),-.21,.21)
	pitch=lerpf(pitch,clampf(vy*.043,-.22,.25) if airborne else slope+chassis.pitch,1.-exp(-dt*5.7))
	roll=lerpf(roll,-bank-turn*speed*.006,1.-exp(-dt*6))
	var vibration:float=(.020*sin(route_meters*7.76) if surface_id==3 else (.024*sin(route_meters*3.25) if surface_id==2 else .0))
	if airborne:vibration=0.
	truck.position=Vector3(pos.x,altitude+.075+vibration,pos.y);truck.rotation=Vector3(roll,heading,pitch)
	for w in wheels:w.rotate_z(-speed*dt*1.8)
	if freight.get_parent()==truck:freight.position=Vector3(-.94,1.10,cargo_shift);freight.rotation.x=-cargo_shift*.22
	shoe_buckle.visible=stage=="drive" and (rope_grip.available(cargo_shift/.68,speed,catch_window,correction) or correction>0);shoe_buckle.position=Vector3(-.96,1.83,cargo_shift+signf(cargo_shift)*.55)
func can_talk_to(person:Node3D)->bool:
	var threshold:=3.3 if person==land.miller else 4.3
	return visit_pos.distance_to(Vector2(person.global_position.x,person.global_position.z))<threshold

func visit_chat(person:Node3D)->void:
	if person==visit_speaker and time-talk_started_at<2.6:return
	var words:String
	if person==land.miller:
		var first:="听见那声咔嗒了？哎，把脚收回来！当学徒那年，我就在袋子底下丢过一只鞋。" if signed_level==1 else "伊娅！开窗！……看我这嗓门，磨盘一响，说话就忍不住喊。"
		if roadside and signed_level==0:
			first="我就知道他又满山找扳手去了。你瞧，轮轴好好的。倒是这风，吹到果园就跟人回了家似的。" if orchard_clue else "你把车停这儿吧。瞧那轮子，半晌都没挪过一齿。"
		if visit_archive and signed_level==1:first="还在呢，那袋麦半寸都没往下滑。你说我怎么每回路过，还得抬头瞧一眼？"
		var next:="头一个袋子上去，我冲它鞠了个躬。你可别学给伊娅看。" if signed_level==1 else "她肯定把那块焦边儿的藏起来了。你去问，她肯分你半块。"
		if roadside and signed_level==0:next="我以为是麦子卡住了，掏了一袖子糠，才发现山下有风，这儿偏偏没有。"
		if bakery_moved and signed_level==2:
			first="我又冲蓝窗喊伊娅了。喊完才想起来，人家连炉子都搬去码头了。"
			next="一开磨盘就想喊她来搬面，几十年的毛病。得，找个面袋缝上「送蓝棚」。"
		words="米拉：「"+(first if visits_to_miller%2==0 else next)+"」"
		visits_to_miller+=1
	else:
		var first:="你来得正巧。这个底儿焦了一点，我最爱吃的，分你一半。" if signed_level==2 else "麦袋是上来了，面粉还得等等。坐会儿？我给你把凳子擦擦。"
		var next:="我家以前靠手磨。磨一把，吃一口，到晚上，袋子还是空的。"
		if signed_level==2:
			next="焦边蘸点汤才香。你要在路上就把它啃了，那我拦不住。"
			if visits_to_miller>1:next="米拉又跟你说是我藏的？你回去问问她，那另外半块叫谁给吃啦。"
		words="伊娅：「"+(first if visits_to_baker%2==0 else next)+"」"
		visits_to_baker+=1
	if visit_speaker!=person:turned_to_listen=time
	visit_speaker=person;talk_started_at=time
	tell(words);audio.play_cue("page")

func begin_visit()->void:
	visit_speaker=null;visits_to_miller=0;visits_to_baker=0
	statement.hide();ticket.hide();land.miller.show()
	if visitor==null:visitor=art.courier(self)
	for candidate:Vector2 in [Vector2(93.8,-4.6),Vector2(93.0,-5.8),Vector2(92.0,-7.12),Vector2(94.0,-9.2)]:
		if can_visit(candidate):visit_pos=candidate;break
	visitor.show();visitor.position=land.surface(visit_pos);enter("visit");notify_time=0.
func can_visit(p:Vector2)->bool:
	if not land.valid(p,true) or p.distance_to(Terrain.TOWER)>16.:return false
	var local:=truck.to_local(land.surface(p))
	return local.x< -3.26 or local.x>3.25 or absf(local.z)>1.46

func settle_delivery()->void:
	if assessed:return
	if health<30:enter("broken");statement.text="风囊已损坏 · R 从风坊重来";statement.show();return
	signed_level=2 if wind_units()>=FULL_ENOUGH else 1;land.apply_result(signed_level)
	rate_tip=floori(wind_units()/20.)*5
	decline=0 if health>=90 else (15 if health>=60 else 36)
	bell_bonus=12 if chime_taken and not bell_returned else 0
	gross=60+rate_tip+pad_tip+bell_bonus-decline
	assessed=true;order_signed.emit(signed_level,gross,wind_units(),route_name())
	audio.set_scene("yard")
	work_sounds.release()
	enter("awaken");posed=false;notify_time=0.
func route_name()->String:
	if lost_valley:return "旧磨沟"
	if bridge_cleared:return "借风越桥"
	if stone_lane:return "背风石巷"
	return "橄榄园自由道"
func bill()->void:
	enter("signed");statement.hide();ticket.set_receipt(self);audio.play_cue("win")
	var text_result:="磨盘运粮 · 蓝窗开炉" if signed_level==2 else "起重绞盘复工 · 等待下一阵风"
	statement.text="西风签收　·　%s\n\n%s　余风 %d / 100　囊体 %d%%\n运费 60　余风小费 %d　软垫 %d　破损 −%d%s\n导风罩租金 −%d　　本单净收 %d 枚\n\n米拉：「%s」\nE 返港　　Tab 留在磨坊走走"%[text_result,route_name(),wind_units(),floori(health),rate_tip,pad_tip,decline,"　寻铃 +12" if bell_bonus else "",HOOD_COST if rented else 0,gross-(HOOD_COST if rented else 0),"让伊娅把窗推开吧。" if signed_level==2 else "粮袋终于吊起来了。"]
	if roadside:statement.text=statement.text.replace("E 返港","E 回双弯")
func tick_test_wheel(dt:float)->void:
	if not is_instance_valid(test_wheel) or stage!="visit":return
	if prior_level>0:test_wheel.rotation.z+=dt*2.4;return
	if vane_turn<0.:return
	var making_contact:=vane_turn<.28
	vane_turn+=dt
	if making_contact and vane_turn>=.28:audio.play_cue("buckle")
	var spin:=smoothstep(.22,.37,vane_turn)*(1.-smoothstep(.41,1.65,vane_turn))
	test_wheel.rotation.z+=dt*5.4*spin
	if vane_turn>=1.76:
		vane_turn=-1.
		if at_test_stand():
			if not vane_read:vane_read=true;vane_tested.emit()
			tell("米拉：「就这么点儿出息，一松手就歇。你说果园那架还转？那我的面包有救了。车上有只空风囊，陪我去兜一袋？」" if orchard_clue else "米拉：「瞧，没卡。昨儿我还冤枉它了。山下风大，我车上那只空囊倒是闲着……你肯替我跑一趟么？」",8.)

func _physics_process(dt:float)->void:
	if chart.visible:return
	tick_test_wheel(dt)
	if borrowed_truck and stage=="drive" and last_road_snapshot.distance_to(pos)>12.:save_mill_work()
	time+=dt;phase_time+=dt;notify_time=maxf(0,notify_time-dt);cooldown=maxf(0,cooldown-dt);punch=maxf(0,punch-dt*1.25)
	land.tick(dt,time)
	if wind_job:work_sounds.tick(land,stage)
	var vane_reply:=stage=="visit" and vane_read and vane_turn<0. and vane_look_until>time and notify_time>0. and at_test_stand()
	land.people.shift.attend(land.people,land.miller if vane_reply else (visit_speaker if stage=="visit" else null),dt)
	land.people.tick(land,time,land.result_blend,phase_time,stage=="awaken")
	if bakery_moved:
		land.people.dough.hide();land.people.lamp.hide();land.people.bakery_window.hide();land.people.bread_tray.hide();land.people.bakery_awn.scale.x=.1
		for plume in land.bakery_smoke:plume.hide()
		for shutter in land.shutters:shutter.rotation.z=0
	route_events.tick(time,chime_taken or bell_returned)
	var aim:=compass_dest-pos
	needle.rotation.y=lerp_angle(needle.rotation.y,-aim.angle()-heading,1.-exp(-dt*5.2))
	if not compass_title.is_empty() and aim.length()<3.7:
		tell("到达标记 · "+compass_title);compass_title="";compass_dest=Terrain.MILL_PORT;chart.active=-1
	land.coastal.tick(time,blessing or branch_spent)
	cab_bell.rotation.z=sin(time*4.1)*(.10+absf(speed)*.012)
	mixer_clock+=dt
	if mixer_clock>.09:
		mixer_clock=0.;var wave:=Wind.pressure(pos,time);var hollow:=.65 if pos.y< -15 else 1.
		hear_wind.volume_db=-29+(wave*10+minf(absf(speed),12)*.45)*hollow
		hear_wind.pitch_scale=.91+.15*wave
		audio.bg.volume_db=-19 if stage in ["crane","awaken","signed","visit"] else -15
	var right:=float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
	var forward:=float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))-float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	match stage:
		"load":porter.move(dt,Vector2(right,-forward))
		"strap":
			var t:=smoothstep(0,.70,phase_time);freight.global_position=loaded_from.lerp(truck.to_global(Vector3(-.94,1.10,0)),t)+Vector3.UP*sin(t*PI)*.61
			if phase_time>=.70:
				freight.reparent(truck,false);freight.position=Vector3(-.94,1.10,0);freight.rotation=Vector3.ZERO;enter("drive");land.apprentice.hide();passenger.show();land.target_ring.show();audio.set_scene("road");tell("沿风廊开出村 · 布袋会随采风鼓起");save_mill_work()
		"drive":drive(dt,forward,right)
		"mill_lane":drive_mill_lane(dt,forward,right)
		"crane":
			if crane.tick(dt,right):
				health=maxf(0,health-crane.damage);pad_tip=6 if crane.gentle else 0
				crane.queue_free();crane=null;freight.rotation=Vector3.ZERO;settle_delivery()
		"awaken":
			if phase_time>(5.35 if wind_job and signed_level==2 else 4.6):bill()
		"visit":
			var v:=Vector2(right,-forward).limit_length(1)
			var next:=visit_pos+v*dt*Porter.WALK_SPEED
			if can_visit(next):visit_pos=next
			visitor.position=land.surface(visit_pos)
			if v.length()<.1 and vane_look_until>time and vane_turn>=0. and vane_turn<.48 and at_test_stand():
				var reach_position:=visit_pos.move_toward(vane_stance,dt*4.1)
				if can_visit(reach_position):
					visit_pos=reach_position;visitor.position=land.surface(visit_pos)
			if v.length()>.1:
				vane_look_until=-1.
				visitor.rotation.y=atan2(v.x,v.y)
				if visit_speaker or reading_bakery_note:
					visit_speaker=null;reading_bakery_note=false;notify_time=0.
			visitor.visible=visit_speaker==null
			var reaching:=vane_turn>=0. and vane_look_until>time and at_test_stand()
			if reaching:
				visitor.rotation.y=lerp_angle(visitor.rotation.y,vane_facing,1.-exp(-dt*14.))
			var hand:=visitor.get_node("ArmR") as Node3D
			var stroke:=1.-smoothstep(.43,.89,vane_turn) if reaching else 0.
			hand.rotation.x=lerpf(hand.rotation.x,-2.26*stroke,1.-exp(-dt*13.))
			if inspector_spanner:inspector_spanner.visible=stroke>.12
			if visit_speaker:
				var eye:=MILL_TALK_VIEW if visit_speaker==land.miller else OVEN_TALK_VIEW
				var facing:=atan2(eye.x,eye.z)+.16
				var weight:=smoothstep(0.,.52,time-turned_to_listen)
				visit_speaker.rotation.y=lerp_angle(visit_speaker.rotation.y,facing,weight)
				if visit_speaker==land.people.baker and land.people.dough.visible:land.people.shift.draw_peel(land.people)
			miller_face.perform(dt,time,Vector2(-.19,.03) if visit_speaker==land.miller or vane_reply else Vector2.ZERO,.35,visit_speaker==land.miller or vane_reply)
			baker_face.perform(dt,time,Vector2(.16,.09) if visit_speaker==land.people.baker else Vector2.ZERO,.56,visit_speaker==land.people.baker)
			for s in [-1,1]:
				var limb:=visitor.get_node("LegL" if s==-1 else "LegR") as Node3D;limb.rotation.x=sin(time*10)*.39*s*v.length()
	update_cargo(dt);draw_camera(dt);update_ui()
func update_cargo(_dt:float)->void:
	var looking:=stage=="visit" and visit_speaker==null and not reading_bakery_note
	miller_tag.visible=looking and can_talk_to(land.miller)
	baker_tag.visible=looking and not bakery_moved and can_talk_to(land.people.baker)
	if bakery_posting:bakery_posting.visible=looking and can_talk_to(land.people.baker)
	var size:=charge/100.
	if stage=="awaken":size*=1.-.86*smoothstep(.12,2.7,phase_time)
	if stage in ["signed","visit"] and not visit_archive:size*=.14

	if stage=="awaken" or stage in ["signed","visit"] and not visit_archive:
		mill_feed.draw_feed(freight,size,phase_time if stage=="awaken" else 5.)
	else:mill_feed.hide()
	skin.scale=Vector3(.81+.49*size,.62+.55*size,.81+.50*size)
	cord.position.y=-.40+.54*size;hood.position.y=.72+.43*size
	for j in vanes.size():vanes[j].rotation.z=-.72+size*.69+.10*sin(time*(4.+size*4)+j)
	wear.update(freight,"sack",health)
	for i in wisps.size():
		var n:=wisps[i];n.visible=punch>.02
		if n.visible:
			var u:=1.-punch;var a:=i*TAU/wisps.size()
			n.position=Vector3(pos.x,altitude+.46,pos.y)+Vector3(cos(a)*(1.55+u*4.1),sin(PI*u)*.52,sin(a)*(1.55+u*4.1))
			n.rotation.y=-a;n.scale=Vector3(.72+punch*1.08,.045,.11)
	for i in notes.size():
		var n:=notes[i];n.visible=stage=="drive" and current_gain>2.0
		if n.visible:
			var u:=fposmod(time*1.95+i*.25,1)
			n.global_position=freight.global_position+Vector3(-Wind.FLOW.x,0,-Wind.FLOW.y)*(1-u)*2.75+Vector3.UP*(.9+.34*sin(u*PI))
			n.scale=Vector3.ONE*(.10+(1-u)*.34)
var work_camera:=preload("res://work_camera.gd").new()
func draw_camera(dt:float)->void:
	var look:Vector3
	var offset:Vector3
	match stage:
		"offer","load","strap":
			var at:Vector3=freight.global_position if porter==null else porter.follow_anchor
			look=truck.position.lerp(at,.72)+Vector3.UP*.82
			offset=Vector3(5.5,8.5,9.9)
			if stage=="offer":
				look=land.apprentice.global_position.lerp(freight.global_position,.42)+Vector3.UP*.95
				offset=Vector3(3.9,2.6,5.4)
		"crane":
			var mid:Vector3=crane.start.lerp(crane.pad,.57)
			look=mid.lerp(freight.global_position,.30)+Vector3.UP*.75
			offset=Vector3(-7.4,8.5,6.2)
		"awaken","signed":
			var tower:Vector3=land.tower_root.global_position
			var result_focus:=tower+Vector3(-5.27,1.77,-.52) if signed_level==1 else tower+Vector3(-5.91,1.76,-10.08)
			var result_view:=Vector3(-5.83,1.66,-2.93) if signed_level==1 else Vector3(-7.65,1.86,-2.54)
			if signed_level==2 and not bakery_moved:
				# Both faces remain on opposite sides of the peel, with the furnace
				# behind the baker. Stay on the street side throughout the transfer.
				var baker_chest:Vector3=land.people.baker.global_position+Vector3.UP*1.19
				var basket:Vector3=land.festival.first_loaf.global_position
				var offer:=smoothstep(2.72,3.96,land.feed_age)
				result_focus=baker_chest.lerp(basket,.36+.16*offer)+Vector3.UP*.15
				result_view=Vector3(-4.42,.86,-.77).lerp(Vector3(-3.92,.51,-.19),offer)
			elif signed_level==1:
				var hands:Vector3=land.people.grain.to_global(Vector3(-.22,.37,.24))
				var shoulder:Vector3=land.miller.global_position+Vector3.UP*1.39
				result_focus=shoulder.lerp(hands,.55)
				result_view=Vector3(-3.70,.82,-2.18)
			if stage=="signed":
				# Keep the invoice steady while the kitchen continues working.
				# The resident and the basket stay in the left two thirds of frame.
				if signed_level==2 and not bakery_moved:
					result_view=Vector3(-5.10,.94,-.69)
					result_focus=tower+Vector3(-6.50,1.27,-10.00)
				result_focus+=Basis.looking_at(-result_view,Vector3.UP).x*.96
			look=result_focus
			offset=result_view
			if stage=="awaken":
				var inlet:Vector3=freight.global_position.lerp(mill_feed.receiver.global_position,.62)+Vector3.UP*.74
				var lift:Vector3=tower+Vector3(-4.9,1.80,-.96)
				var trace:=smoothstep(.70,1.89,phase_time)
				look=inlet.lerp(lift,trace)
				offset=Vector3(-3.92,1.50,-2.16).lerp(Vector3(-6.94,2.41,-4.21),trace)
				var reveal:=smoothstep(1.29,2.65,phase_time) if signed_level==2 else smoothstep(1.79,2.82,phase_time)
				look=look.lerp(result_focus,reveal)
				offset=offset.lerp(result_view,reveal)
		"visit":
			look=land.surface(visit_pos)+Vector3.UP*1.15;offset=Vector3(0,7.8,8.5)
			if vane_look_until>time and at_test_stand() and not visit_speaker:
				var shoulder:=visitor.global_position+Vector3.UP*1.18
				look=shoulder.lerp(test_wheel.global_position,.58)
				offset=Vector3(-3.45,1.1,1.28)
			elif visit_speaker:
				look=visit_speaker.global_position+Vector3.UP*1.34
				offset=MILL_TALK_VIEW if visit_speaker==land.miller else OVEN_TALK_VIEW
		_:
			view_heading=lerp_angle(view_heading,heading,1.-exp(-dt*4.1))
			var f:=Vector3(cos(view_heading),0,-sin(view_heading))
			look=truck.position+f*3.20+Vector3.UP*1.24
			offset=-f*11.55+Vector3.UP*(6.55+.33*punch)
			if stage=="drive":
				# The truck stays in its normal chase position. On the last
				# straight, the driver can see the full rotor over the cab.
				var approach_weight:=1.-smoothstep(9.,28.,pos.distance_to(Terrain.MILL_PORT))
				var landmark:=land.tower_root.global_position+Vector3(-1.35,6.28,-.40)
				var glance:=(landmark-look)*(.46*approach_weight)
				look+=glance
				offset-=glance+(f*1.65+Vector3.UP*.37)*approach_weight
	var factor:=1.-exp(-dt*(5.7 if stage=="drive" else 4.8))
	camera_focus=camera_focus.lerp(look,factor) if posed else look
	var pose:=Transform3D(Basis.looking_at(-offset,Vector3.UP),camera_focus+offset)
	cam.transform=cam.transform.interpolate_with(pose,factor) if posed else pose;posed=true
	cam.fov=lerpf(cam.fov,53.+3.0*smoothstep(5.,12.,absf(speed)) if stage=="drive" else 54.,1.-exp(-dt*2.1))
	work_camera.focus(cam,camera_focus,1.-smoothstep(1.65,2.65,phase_time) if stage=="awaken" else 0.)
	if is_instance_valid(porter):porter.cutaway.update(cam,porter.courier)
func update_ui()->void:
	var at_handover:bool=stage=="drive" and pos.distance_to(Terrain.MILL_PORT)<6.8 and absf(speed)<1.9
	var local:=""
	var head:="西风过境　/　橄榄风坊"
	var intent:="将一袋西风送到山顶磨坊"
	var keys:="E 接下委托　 B 租导风罩 12 枚　 Q 听米拉说　 Esc 返港"
	match stage:
		"offer":
			intent="米拉：瞧，麦袋还吊在半空。帮我把这袋风送到磨坊吧。"
			if prior_level>0:keys+="　 Tab 回访磨坊";intent="上回 "+previous_receipt
			local="E 接单搬起风囊"+("　·　导风罩已租" if rented else "")
		"load","strap":
			keys="WASD 走位　 E 抬起 / 放下 / 装车　 Q 转货　 Esc 返港";local=porter.prompt() if porter!=null else "系紧风囊"
		"drive":
			head="西风过境　/　"+("旧磨沟" if lost_valley and pos.x<82 else ("北坡风车" if pos.x>82 else ("背风石巷" if pos.y< -13 else ("橄榄山脊" if pos.x>0 else "海崖驿道"))))
			keys="W S 油门 / 刹车　 A D 转向　 空格 跳"
			if pos.x< -31:intent="沿白石路穿橄榄门 · 路旁小祠可取丰收枝"
			elif pos.x<0:intent="穿门后找青铜风口 · 往山顶大风车走"
			elif pos.x<23:intent="顺风廊采风 · 留足 80 可开炉"
			elif pos.x<37:intent="风会先吹动布旗，再推空货车过路"
			elif pos.x<82:intent="石巷保风　/　断桥借风　/　谷底补风"
			else:intent="在磨坊金圈旁停稳，E 接吊索"
			if pos.distance_to(preload("res://zephyr_coast.gd").SHRINE)<5 and absf(speed)<2.3:local="E 听守祠人说"
			if pos.x>48 and pos.x<59 and absf(pos.y)<4:local="断桥　空格起跳 · 空中再按放风"
			if pos.y< -16 and pos.x>45 and pos.x<66:local="看旗等风掀帆 · 也可减速从帆下穿过"
			if lost_valley and pos.x<78:local="谷底青铜风廊在右侧"
			if pos.distance_to(Terrain.MILL_PORT)<6.8:local="E 系索交风" if absf(speed)<1.9 else "松油或 S 刹车"
			if pos.distance_to(Vector2(65,16.1))<4.7 and absf(speed)<2.3:local="E 读旧磨坊刻字"
		"crane":
			head="西风过境　/　磨坊进风座";intent="瞄准进风座的软垫中心";keys="A D 移吊车　 空格 放开吊钩";local=crane.hint
		"awaken":head="西风过境　/　磨坊复工";intent="";keys=""
		"signed":head="西风过境　/　磨坊复工";intent="";keys="E 返港　 Tab 走进磨坊"
		"visit":head="西风过境　/　磨坊回访";intent="米拉在转轮旁。伊娅已搬去船坞，蓝窗留着她的字条。" if bakery_moved else "米拉在转轮旁，伊娅在面包房蓝窗前";keys="WASD 散步　 E 交谈　 Tab 回到风坊　 Esc 返港" if visit_archive else "WASD 散步　 E 交谈　 Tab 查看收据　 Esc 返港"
		"broken":intent="风囊已失去密封";keys="R 重新配送　 Esc 返港"
	if stage=="mill_lane":
		head="西风磨坊";intent=""
		keys="E 停车下车" if pos.distance_to(LANE_PARK)<4.8 and absf(speed)<1.6 else ""
	if roadside and stage=="visit":
		head="西风磨坊";intent=""
		keys=""
		if visit_pos.distance_to(ROAD_GATE)<1.65:keys="F　开车回双弯　　E　直接返程" if rolling_arrival and not borrowed_truck else "E 上车回双弯"
		elif can_talk_to(land.miller):keys="E 和米拉聊聊"
		elif can_talk_to(land.people.baker):keys="E 读门上字条" if bakery_moved else "E 和伊娅聊聊"
		if at_test_stand():
			keys=("Q　回风坊车接着跑" if not mill_run.is_empty() else "Q　去看米拉的风坊车") if vane_read and prior_level==0 and not borrowed_truck else ("E　听听风轴" if prior_level>0 else ("E　用扳手试轴" if tools_returned else "E　拨一下风叶"))
			if vane_turn>=0.:keys=""
	if roadside:keys=keys.replace("返港","回双弯")
	title.text=head;objective.text=intent;guide.text=keys+("　 M 运单地图" if stage in ["drive","offer"] else "")
	if roadside and stage=="signed":guide.text="E 回双弯　 Tab 走进磨坊"
	if stage=="offer":
		guide.text="Q 问米拉　 F1 行前准备" if not offer_details else "B 租导风罩 12 枚　 M 运单地图　 Esc 返港　 F1 收起"
		if prior_level>0 and not borrowed_truck:guide.text+="　 Tab 回访磨坊"
		if borrowed_truck and offer_details:guide.text=guide.text.replace("Esc 返港","Esc 回双弯")
	var listening:=stage=="visit" and visit_speaker!=null
	if reading_offer and not offer_details:
		guide.text="E　接下委托" + ("　　 Q　"+OFFER_NEXT[talk_step] if time-offer_line_at>=2.6 else "")
		local=""
	title.visible=not listening and not reading_offer and (not wind_job or stage not in ["awaken","signed"])
	objective.visible=not listening and not reading_offer and not intent.is_empty() and not at_handover
	guide.visible=not guide.text.is_empty() and not listening and stage not in ["awaken","signed"] and not at_handover
	if stage=="drive":
		var reread:=time<recall_until
		var leg_visible:=road_card.reading(intent,time)
		title.visible=phase_time<6.5 or reread
		objective.visible=not at_handover and (leg_visible or reread)
		objective.position.y=69. if title.visible else 24.
		guide.visible=not at_handover and (phase_time<6.5 or reread)
		if guide.visible:guide.text+="　 F1 查看操作"
	else:
		objective.position.y=69.
	if reading_bakery_note:
		title.hide();objective.hide();guide.text="WASD　走开";guide.show()
	if listening and time-talk_started_at>=2.6:
		guide.text="E　再聊一句　　 WASD　走开";guide.show()
	if roadside and not borrowed_truck and visit_speaker==land.miller:
		guide.text=("Q　回借来的风坊车" if not mill_run.is_empty() else "Q　跟米拉下山借风坊车")+"　　 WASD　走开";guide.show()
	seal.text="可用运费　%d 枚"%wallet if stage=="offer" else ("导风罩已租" if rented else "")
	if stage=="offer" and charter_branch:seal.text+="　·　商号赠丰收枝"
	seal.visible=not reading_offer and stage in ["offer","load","drive"] and not seal.text.is_empty() and (stage!="offer" or offer_details or rented)
	bag_tag.visible=stage in ["load","drive","crane"]
	if bag_tag.visible:
		bag_tag.text="余风 %d"%wind_units()+("　采风 ↑" if stage=="drive" and current_gain>2 else ("　可开炉" if charge>=80 and stage=="drive" else ""))
		if blessing:bag_tag.text+="　✦"
		if health<90:bag_tag.text+="　囊体 %d%%"%floori(health)
		if stage=="drive":bag_tag.text+="　"+rope_grip.hint(cargo_shift/.68,speed,catch_window,correction)
		var pt:=freight.global_position+Vector3.UP*1.65
		bag_tag.reset_size();bag_tag.position=(cam.unproject_position(pt)+Vector2(16,-18)).clamp(Vector2(14,112),Vector2(1255-bag_tag.size.x,560))
	balance.visible=stage=="drive" and Catch.show_balance(cargo_shift/.68,catch_window,correction)
	if balance.visible:balance.position=bag_tag.position+Vector2(5,bag_tag.size.y-1);balance.queue_redraw()
	action.text=notify_text if listening or reading_offer or reading_bakery_note or notify_time>0 else local;action.visible=(not wind_job or stage!="awaken") and not statement.visible and not ticket.visible and not action.text.is_empty()
	action.reset_size();action.position=Vector2((1280-action.size.x)*.5,574)
