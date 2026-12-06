extends Node3D

signal checkpoint(record:Dictionary)
signal completed(song:bool,integrity:float,bought:bool)
signal left_dock(pay:int)
signal mill_turnoff
signal canal_turnoff
const Junction:=preload("res://coast_junction.gd")
var mill_spur:=PackedVector2Array()
var canal_spur:=PackedVector2Array()
var rolling_canal:=false
var rolling_mill:=false
var crossing_region:=false
const CANAL_EXIT_X:=1526.
func at_canal_exit()->bool:
	return return_trip and stage=="drive" and not layby.outside and near(land.road(CANAL_EXIT_X,false,3.2),4.2) and absf(speed)<1.7

var saw_mill_lane:=false
var saw_orchard:=false
var mill_stop:=false
var return_trip:=false
var turnoff_sign:Node3D

func at_mill_turnoff()->bool:
	return stage=="drive" and near(land.road(431.,false,-9.),3.7) and absf(speed)<1.7

func begin_return_trip()->void:
	return_trip=true
	pos=land.road(END-18.,false,-2.85)
	yaw=PI;speed=0.;chassis.reset();velocity=Vector2.ZERO
	switch("drive");mount_bell();worker.hide();save()
const END:=1584.
var land:=preload("res://bell_valley.gd").new()
var encounters:=preload("res://bell_encounters.gd").new()
var clay_piece:Node3D
var mountain_cup:Node3D
var shard_start:=Transform3D.IDENTITY
var fitting_start:=Vector3.ZERO
var camp_shard:Node3D
var felt_pad:Node3D
var rigging_repaired:=false
var lift:=preload("res://foundry_lift.gd").new()
var first_worked:=false
var yard_voices:Array[AudioStreamPlayer3D]=[]
var mallet_grip:=preload("res://bell_mallet_grip.gd").new()
var mallet:Node3D
var letter_prop:Node3D
var boarding_age:=-1.
var fade:=ColorRect.new()
var take_ferry:=false
var coast:=preload("res://bell_coast.gd").new()
var blessing:=false
var fog_reach:=-999.
var fog_origin:=-999.
var fog_path:=Vector2.ZERO
var mist_wait:=0.
var rotation_walk:=0.
var wheels:Array[Node3D]=[]
var art:=preload("res://workshop.gd").new()
var audio:=preload("res://sound.gd").new()
var freight:=preload("res://bell_cast.gd").new()
var wind_job:=false
var berth_origin:=Vector2.ZERO
var berth_heading:=0.
var berth_travel_time:=0.
var truck:Node3D
var worker:Node3D
var yoke:Node3D
var pilot_berth:=preload("res://port_pilot_berth.gd").new()
var answer_water:Node3D
var quay_occlusion:=false
var port_crane:=preload("res://port_bell_crane.gd").new()
var port_tackle := preload("res://port_bell_tackle.gd").new()
var rig:Node3D
var cam:=Camera3D.new()
var work_camera:=preload("res://work_camera.gd").new()
var atmosphere:=Environment.new()
var daylight:=DirectionalLight3D.new()
const Daylight:=preload("res://island_daylight.gd")
var sky_colors:ShaderMaterial
var sun_step:=-1
var compatibility:=RenderingServer.get_current_rendering_method()=="gl_compatibility"
var quay_lamps:Array[OmniLight3D]=[]
var tone:=AudioStreamPlayer.new()
var reply:=AudioStreamPlayer3D.new()
var cup_call:=AudioStreamPlayer3D.new()
var cup_age:=10.
var tracks:Array[AudioStream]=[]
var rings:Array[Node3D]=[]
var stage:="opening"
var record:Dictionary={}
var fitted:=false
var previously_paid:=false
var letter_history:=0
var learned:=false
var packed:=false
var carried:=false
var gate_passed:=false
var depot_turned:=false
var visited:=0
var hp:=100.
var pos:=Vector2(7.35,0)
var porter:=Vector2(-5.,-4.)
var yaw:=0.
var speed:=0.
var mill_working:=false
var tool_memory:Dictionary={}
var tool_roll:=preload("res://orchard_tool_roll.gd").new()
var layby:=preload("res://orchard_layby.gd").new()
var road_traffic:=preload("res://bell_road_traffic.gd").new()
var road_walkers:=preload("res://bell_road_walkers.gd").new()
var road_motors:=preload("res://bell_road_motors.gd").new()
var chassis:=preload("res://road_chassis.gd").new()
var wheel_traces:=preload("res://zephyr_wheels.gd").new()
var velocity:=Vector2.ZERO
var steer_rate:=0.
var swing:=0.
var swing_v:=0.
var slip:=0.
var hit_lock:=0.
var echo_age:=9.
var reply_at:=.65
var echo_goal:=Vector3.ZERO
var echo_pitch:=1.
var echo_return:=false
var phrase:=""
var phrase_left:=0.
var yard_chat_age := -1.0
var performed_caption:=" "
var girl_shawl:MeshInstance3D
var girl_ribbons:MeshInstance3D
var cloth_follow:=0.
var heard_red_sail := false
var phrase_priority:=0
var elapsed:=0.
var age:=0.
var checkpoint_at:=Vector2.ZERO
var manifest:=preload("res://bell_manifest.gd").new()
const SpeakerPose:=preload("res://speaker_pose.gd")
var foreman_face:=SpeakerPose.new()
var apprentice_face:=SpeakerPose.new()
var daughter_face:=SpeakerPose.new()
var ferryman_face:=SpeakerPose.new()
var sailmaker_face:=SpeakerPose.new()
var pilot_face:=SpeakerPose.new()
var waybill:=preload("res://bell_waybill.gd").new()
var driven_sections:=PackedByteArray()
var guide:=preload("res://bell_guidance.gd").new()
var ui:=CanvasLayer.new()
var title:Label
var caption:Label
var controls:Label
var ledger:Label
var cam_started:=false
var last_region:=-1
var old_road:=false
const Catch:=preload("res://cargo_catch.gd")
var rope_grip:=Catch.new()
const BELL_RAIL:=.83
var catch_side:=0
var catch_left:=0.0
var brace_left:=0.0
var catch_calm:=0.0
var catch_hit:=false
var first_catch_seen:=false
var cue_strap:Node3D
var bell_tag:=preload("res://freight_tag.gd").new()
var girl:Node3D
var yard_daughter_face:=SpeakerPose.new()
var convoy:=preload("res://harbor_convoy.gd").new()
var lookout_age:=-1.
var reef_marker:Node3D
const MALLET_HANDOFF:=23.8
const SMITH_REST:=Vector3(-2.76,0.,-.98)
const INVITATION_AT:=27.0
const ACCEPT_AT:=17.0
var last_open_press:=-10.
var cut_index:=-1
var cinema_bars:=Control.new()
var opening_swell:=preload("res://opening_bell_swell.gd").new()
var lookout_seen:=false
var pilot_lamp:Node3D
var port_signal:Node3D
var cup_signal:Node3D
var reflected_light:=OmniLight3D.new()
var last_knock:=-10.
var tag_text:=""
var tag_time:=0.0
var clear_fog:=0.
var finished_view:=false
var lesson_hits:=0
var lesson_hold:=-1.
var answer_time:=-1.
const CUP_ASSIST_LEAD:=.36
const CUP_ASSIST_PITCH:=.88
var lesson_assist:=false
var song_beat:=-1
var pause_panel:=false
var tailwind:=0.
var engine_note:=AudioStreamPlayer3D.new()
var cab_cover:Node3D
var wind_tapes:=preload("res://cab_wind_tape.gd").new()
var wind:=0.
var shake:=0.
var focus_smooth:=Vector3.ZERO
var sea_mist := preload("res://harbor_mist.gd").new()
var tick_ui:=0.

var family_bay:=false
var crossing:=preload("res://bay_crossing.gd").new()
var ferry_story:=false
func _ready()->void:
	ferry_story=bool(record.get("ferry_story",family_bay))
	land.ferry_basin=ferry_story
	driven_sections.resize(101)
	add_child(land);land.build();coast.build(land);lift.build(land.stations.yard);lift.echo_bluff(land);encounters.build(self)
	preload("res://bell_terraces.gd").new().build(land)
	turnoff_sign=preload("res://mill_road_sign.gd").new()
	land.add_child(turnoff_sign);turnoff_sign.position=land.surface(land.road(432.,false,-10.5))
	turnoff_sign.make("西风磨坊","双弯岔口")
	var quay_sign:=preload("res://mill_road_sign.gd").new()
	land.add_child(quay_sign);quay_sign.position=land.surface(land.road(CANAL_EXIT_X,false,8.8))
	quay_sign.make("渠首沿岸路","白帆港西口")
	turnoff_sign.set_process(mill_working)
	mill_spur=Junction.survey(land,Junction.MILL)
	canal_spur=Junction.survey(land,Junction.CANAL)
	if not land.bay_lane.is_empty():
		crossing.build(land)
		Junction.pave(land,land.bay_lane)
		var bay_sign=preload("res://mill_road_sign.gd").new()
		land.add_child(bay_sign);bay_sign.position=land.surface(land.road(land.BAY_ENTRY-5.,false,5.8))
		bay_sign.make("旧渡湾","回湾坡")
		var fork_sign=preload("res://mill_road_sign.gd").new()
		land.add_child(fork_sign);fork_sign.position=land.surface(land.road(land.FORK+50.,true,5.9))
		fork_sign.make("老船主家","红棚沿水走")
	Junction.pave(land,mill_spur);Junction.pave(land,canal_spur)
	add_child(audio);audio.set_scene("yard");audio.bg.volume_db=-23.
	land.cup.add_child(cup_call);cup_call.stream=preload("res://audio/ferryman_cup.wav");cup_call.unit_size=19.;cup_call.max_distance=99.;cup_call.volume_db=-2.
	add_child(tone);land.add_child(reply);reply.max_distance=190.;reply.unit_size=30.;reply.volume_db=-3
	for key in ["bronze_reply","ferryman_cup","harbor_horn","pilot_horn","family_bronze"]:tracks.append(load("res://audio/"+key+".wav"))
	land.stations.port.add_child(pilot_berth);pilot_berth.build(land)
	land.harbor_frame.add_child(port_tackle)
	truck=art.truck(self)
	cab_cover=truck.get_node("StormCover")
	wind_tapes.mount(truck,art)
	var loop:=preload("res://audio/passing_freight.wav").duplicate() as AudioStreamWAV
	loop.loop_mode=AudioStreamWAV.LOOP_FORWARD
	loop.loop_end=roundi(loop.get_length()*loop.mix_rate)
	engine_note.stream=loop
	engine_note.unit_size=7.
	engine_note.max_distance=42.
	truck.add_child(engine_note)
	road_traffic.build(self)
	road_walkers.build(self)
	tool_roll.setup(self)
	road_walkers.restore(record.get("road_walkers",{}))
	road_motors.fit(road_traffic)
	wheel_traces.build(self,func():return -yaw,func():return true)
	for w in truck.find_children("*","Node3D",true,false):
		if w.is_in_group("wheels"):wheels.append(w)
	truck.position=land.surface(pos)
	worker=art.courier(self);worker.position=land.surface(porter);add_child(freight)
	freight.carrier=truck
	freight.position=land.frame.global_position+Vector3.UP*.64
	var relic:=preload("res://bell_relic.gd").new()
	clay_piece=relic.shard(worker);clay_piece.position=Vector3(-.15,.85,.35);clay_piece.scale=Vector3.ONE*.66;clay_piece.hide()
	camp_shard=relic.shard(land.helper.get_node("ArmR"));camp_shard.position=Vector3(-.20,-.49,.09);camp_shard.scale=Vector3.ONE*.60;camp_shard.hide()
	mountain_cup=relic.make_horn(land.frame);mountain_cup.position=Vector3(0,1.09,0);mountain_cup.scale=Vector3.ONE*.63;relic.shard(mountain_cup);mountain_cup.hide()
	felt_pad=art.group(truck,Vector3(-1.42,1.25,0));felt_pad.hide()
	art.box(felt_pad,Vector3.ZERO,Vector3(1.75,.089,1.71),"#984e3e")
	for hem in [-.72,.72]:art.box(felt_pad,Vector3(0,.049,hem),Vector3(1.73,.008,.088),"#dbc396")
	yoke=art.group(freight,Vector3.UP*1.48);art.beam(yoke,Vector3(0,0,-1.52),Vector3(0,0,1.52),.093,"#916c43")
	for side in [-1.,1.]:
		art.ring(yoke,Vector3(0,-.06,side*.47),.094,.026,"#e2b665").rotation.x=PI*.5
	for i in 3:
		var ring:=art.ring(self,Vector3.ZERO,1.,.029,"#f7dc8b");rings.append(ring);ring.hide()
	setup_light();add_child(cam);cam.current=true;cam.fov=54;cam.far=2550.
	sea_mist.build(land, atmosphere)
	add_child(ui);guide.state=self;ui.add_child(guide);manifest.state=self;ui.add_child(manifest)
	title=make_label(Vector2(97,26),27,true);caption=make_label(Vector2(98,62),17);controls=make_label(Vector2(0,637),18);ledger=make_label(Vector2(0,571),23)
	for label in [controls,ledger]:
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		label.size=Vector2(1216,47);label.position.x=32
	preload("res://harbour_speech.gd").bind(ledger)
	preload("res://route_action_hint.gd").bind(controls)
	ledger.add_theme_color_override("font_color",Color("#fff1d6"))
	ui.add_child(fade);fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);fade.mouse_filter=Control.MOUSE_FILTER_IGNORE;fade.color=Color("#132e3a");fade.modulate.a=0.
	ui.add_child(bell_tag);bell_tag.build(preload("res://harbour_fonts.gd").body());bell_tag.hide()
	cue_strap=art.group(freight)
	var knot:=art.ring(cue_strap,Vector3(0,1.12,0),.21,.049,"#ffe0a2");knot.rotation.z=PI*.5
	for side in [-1.,1.]:art.beam(cue_strap,Vector3(0,1.1,side*.16),Vector3(0,.49,side*.62),.037,"#efd292")
	cue_strap.hide()
	ui.add_child(waybill);waybill.job=self
	ui.add_child(cinema_bars);cinema_bars.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);cinema_bars.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for edge in [0.,1.]:
		var bar:=ColorRect.new();cinema_bars.add_child(bar);bar.color=Color("#101919");bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
		bar.anchor_right=1.;bar.anchor_top=edge;bar.anchor_bottom=edge;bar.offset_top=-54. if edge>0. else 0.;bar.offset_bottom=0. if edge>0. else 54.
	ui.move_child(cinema_bars,0)
	setup_signal_props()
	girl=art.courier(land.frame,true);preload("res://bell_household.gd").new().dress(girl)
	yard_daughter_face.bind(girl,.31)
	girl_shawl=girl.find_child("ShoreShawl",true,false)
	girl_ribbons=girl.find_child("KerchiefRibbons",true,false)
	preload("res://bell_household.gd").new().rig_daughter(yard_daughter_face)
	girl.position=land.frame.to_local(land.apprentice.global_position)+Vector3(.02,0,.89);girl.rotation.y=1.28
	land.stations.port.add_child(convoy);convoy.position=Vector3(0,-.68,28.)
	foreman_face.bind(land.apprentice,.47);apprentice_face.bind(lift.hand,1.14)
	preload("res://bell_founder.gd").new().dress(land.apprentice,foreman_face)
	daughter_face.bind(coast.daughter,.79);ferryman_face.bind(land.elder,2.3)
	preload("res://old_ferryman.gd").new().fit_face(ferryman_face)
	preload("res://bell_household.gd").new().rig_daughter(daughter_face)
	sailmaker_face.bind(land.helper,1.7);pilot_face.bind(land.captain,2.9)
	add_child(port_crane)
	port_crane.build_station(self,land.surface(land.road(END))+Vector3(-1.42,1.27,0),Vector2(END+1.8,6.5))
	restore();tool_roll.restore(self,record.get("tool_roll",tool_memory));pose(1.);update_hud()

func setup_signal_props()->void:
	preload("res://listening_herm.gd").new().build(land.stations.port,Vector3(-7.6,-.04,15.24),.12,1.35)
	pilot_lamp=preload("res://votive_lamp.gd").build(land.captain.get_node("ArmR"),Vector3(.008,-.960,.088),art)
	pilot_lamp.scale=Vector3.ONE*.32
	var ember:=art.ball(pilot_lamp,Vector3.UP*.82,Vector3(.60,.45,.60),"#ffc782")
	var wick:=StandardMaterial3D.new();wick.albedo_color=Color("#ffcf83");wick.emission_enabled=true;wick.emission=Color("#ffba54");wick.emission_energy_multiplier=2.0;ember.material_override=wick
	for site:Vector3 in [Vector3(-4.1,2.25,14.9),Vector3(5.4,2.25,13.8)]:
		var dock:Node3D=land.stations.port
		art.beam(dock,site-Vector3.UP*2.26,site+Vector3.UP*.48,.069,"#795b44")
		art.beam(dock,site+Vector3.UP*.44,site+Vector3(.51,.44,0),.049,"#9c7651")
		var box_at:=site+Vector3(.44,.14,0)
		var glow:=art.ball(dock,box_at,Vector3(.27,.38,.27),"#fbd299")
		var glass:=StandardMaterial3D.new();glass.albedo_color=Color("#e2b476");glass.emission_enabled=true;glass.emission=Color("#ffc883");glass.emission_energy_multiplier=1.3;glow.material_override=glass
		for sign_y in [-1.,1.]:art.cyl(dock,box_at+Vector3.UP*.17*sign_y,.177,.16,.07,"#806a52",12)
		for dx in [-.105,.105]:art.beam(dock,box_at+Vector3(dx,-.16,.088),box_at+Vector3(dx,.16,.088),.011,"#785e4a")
		var light:=OmniLight3D.new();dock.add_child(light);light.position=box_at;light.light_color=Color("#ffcc8b");light.omni_range=6.5;quay_lamps.append(light)
	# A stationary seamark makes both turns readable across the cut.
	reef_marker=art.group(coast.skiff.get_parent(),Vector3(8.8,-.84,30.))
	for shape in [Vector4(-.85,.05,.38,1.0),Vector4(.25,.07,-.4,1.24),Vector4(.97,.03,.52,.74)]:
		art.ball(reef_marker,Vector3(shape.x,shape.y,shape.z),Vector3(1.8,.94,1.07)*shape.w,"#595d59")
	art.beam(reef_marker,Vector3.ZERO,Vector3.UP*2.42,.09,"#c69761")
	art.box(reef_marker,Vector3.UP*1.77,Vector3(.81,.28,.12),"#fff0cb")
	art.box(reef_marker,Vector3.UP*2.15,Vector3(.81,.28,.12),"#bb5842")
	coast.skiff.get_parent().add_child(opening_swell)
	opening_swell.setup(coast.skiff)
	port_signal=signal_lamp(coast.skiff,Vector3(-1.64,1.34,.12))
	cup_signal=art.ring(land.cup,Vector3.UP*.14,.20,.024,"#ffe3a1");cup_signal.hide()
	for id in ["hollow_yoke","hemp_winch","copper_landing","clay_answer","letter_fold"]:
		var voice:=AudioStreamPlayer3D.new();add_child(voice);voice.stream=load("res://audio/"+id+".wav");voice.unit_size=9.5;voice.max_distance=68.;yard_voices.append(voice)
	mallet=art.group(worker.get_node("ArmR"),Vector3(.015,-.39,.11))
	mallet_grip.fit(mallet)
	art.beam(mallet,Vector3(0,0,-.12),Vector3(0,0,.62),.037,"#916b47").material_override=preload("res://foundry_lift.gd").gantry_stock()
	for ring_at in [-.078,-.035,.21,.25,.29,.51]:
		art.ring(mallet,Vector3(0,0,ring_at),.037,.008,"#c5a272").rotation.x=PI*.5
	art.cyl(mallet,Vector3(0,0,.62),.112,.112,.25,"#ddbb84").rotation.z=PI*.5
	for edge:float in [-.109,.109]:
		art.cyl(mallet,Vector3(edge,0,.62),.114,.114,.027,"#8b5135").rotation.z=PI*.5
	mallet.hide()
	letter_prop=preload("res://bell_household.gd").new().make_letter(coast.daughter.get_node("ArmR"))
	letter_prop.position=Vector3(0,-.32,.20);letter_prop.hide()

func signal_lamp(parent:Node3D,at:Vector3)->Node3D:
	var top:=art.group(parent,at)
	art.beam(top,Vector3.DOWN*1.02,Vector3.UP*.49,.041,"#735842")
	art.beam(top,Vector3.UP*.45,Vector3(.31,.45,0),.034,"#9d8255")
	var lens:=art.ball(top,Vector3(.27,.18,0),Vector3(.30,.36,.27),"#ffeea6")
	var glow:=StandardMaterial3D.new();glow.albedo_color=Color("#ffe7a4");glow.emission_enabled=true;glow.emission=Color("#ffd189");glow.emission_energy_multiplier=3.;lens.material_override=glow
	for sign_y in [-1.,1.]:art.cyl(top,Vector3(.27,.18+sign_y*.17,0),.17,.14,.07,"#75654e")
	return lens

func yard_sound(index:int,point:Vector3,gain:float)->void:
	var voice:=yard_voices[index];voice.global_position=point;voice.volume_db=gain;voice.play()

func make_label(at:Vector2,px:int,serif:=false)->Label:
	var l:=Label.new();ui.add_child(l);l.position=at;l.mouse_filter=Control.MOUSE_FILTER_IGNORE;l.add_theme_font_override("font",preload("res://harbour_fonts.gd").headings() if serif else preload("res://harbour_fonts.gd").body())
	l.add_theme_font_size_override("font_size",px);l.add_theme_color_override("font_color",Color("#fff0d2"));l.add_theme_color_override("font_outline_color",Color("#182d32"));l.add_theme_constant_override("outline_size",5)
	return l

func setup_light()->void:
	sky_colors=Daylight.install(daylight,atmosphere,Daylight.FOUNDRY_BEARING)
	atmosphere.tonemap_mode=Environment.TONE_MAPPER_FILMIC
	atmosphere.tonemap_white=4.
	atmosphere.ssao_radius=.91;atmosphere.ssao_intensity=1.12
	atmosphere.ssao_light_affect=.19;atmosphere.ssao_sharpness=.83
	daylight.directional_shadow_max_distance = 185.
	cam.environment=atmosphere
	add_child(daylight)
	reflected_light.omni_range=4.0
	reflected_light.omni_attenuation=1.45
	reflected_light.light_specular=.17
	reflected_light.hide();add_child(reflected_light)

func evening(value:float)->void:
	var step:=roundi(value*32.)
	if step==sun_step:return
	sun_step=step;var u:=float(step)/32.
	Daylight.set_sky(sky_colors,u)
	daylight.light_color=Daylight.SUN.lerp(Color("#ffd196"),u)
	daylight.light_energy=lerpf(Daylight.DIRECT,1.20,u)*(.69 if compatibility else 1.)
	daylight.rotation_degrees.x=lerpf(-27. if ferry_story else Daylight.ALTITUDE,-17.5,u)
	atmosphere.ambient_light_color=Daylight.FILL.lerp(Color("#9db3d3"),u)
	atmosphere.ambient_light_energy=lerpf(.49 if ferry_story else Daylight.INDIRECT,.36,u)*(.70 if compatibility else 1.)
	for lamp in quay_lamps:lamp.light_energy=1.18*u;lamp.visible=u>.03

func save()->void:
	var step:=stage
	if step in ["listen","altar","inlay","mountain"]:step="drive"
	if step=="first_drop":step="yard"
	if step=="berthing":step="dock"
	if step=="camp_talk":step="drive"
	if step=="crane":step="ring" if is_instance_valid(rig) and rig.phase=="mount" else "dock"
	checkpoint.emit({"shore_revision":4,"lamp_stop":crossing.waiting_at_lamp,"pilot_lamp":crossing.lamp_claimed,"punt_progress":crossing.progress,"punt_trim":crossing.trim,"punt_start":crossing.start,"ferry_story":ferry_story,"rolling_canal":rolling_canal,"rolling_mill":rolling_mill,"tool_roll":tool_roll.snapshot(),"orchard_seen":saw_orchard,"mill_lane_seen":saw_mill_lane,"on_shoulder":layby.outside,"mill_stop":mill_stop,"return_trip":return_trip,"step":step,"first_worked":first_worked,"heard_red_sail":heard_red_sail,"met_quay_smith":port_crane.receiver.met,"fog_reach":fog_reach,"catch_seen":first_catch_seen,"slip":slip,"strap_distance":rope_grip.travel_left,"strap_pull":brace_left,"driven":driven_sections,"events":encounters.snapshot(),"road_lorries":road_traffic.snapshot(),"road_walkers":road_walkers.snapshot(),"repair":rigging_repaired,"pos":pos,"yaw":yaw,"porter":porter,"carry":carried,"turned":depot_turned,"passed":gate_passed,"song":learned,"blessing":blessing,"packed":packed,"visits":visited,"hp":hp,"time":elapsed})
	checkpoint_at=pos

func restore()->void:
	if record.is_empty():return
	if ferry_story and record.get("pilot_lamp",false):crossing.mount_lamp(truck)
	if record.has("driven") and record.driven is PackedByteArray and record.driven.size()==driven_sections.size():driven_sections=record.driven.duplicate()
	first_catch_seen=record.get("catch_seen",false);slip=clampf(record.get("slip",0.),-.83,.83)
	rope_grip.travel_left=clampf(float(record.get("strap_distance",0.)),0.,Catch.RECOVERY_METERS)
	brace_left=clampf(float(record.get("strap_pull",0.)),0.,Catch.DURATION)
	encounters.restore(record.get("events",{}));rigging_repaired=record.get("repair",false)
	heard_red_sail=record.get("heard_red_sail",false)
	port_crane.receiver.met=record.get("met_quay_smith",false)
	saw_orchard=record.get("orchard_seen",false)
	saw_mill_lane=record.get("mill_lane_seen",false);mill_stop=record.get("mill_stop",false);return_trip=record.get("return_trip",false)
	stage=record.get("step","opening");
	fog_reach=clampf(float(record.get("fog_reach",-999.)),-999.,END+205.)
	if stage=="call":stage="opening"
	pos=record.get("pos",pos);yaw=record.get("yaw",yaw);porter=record.get("porter",porter);carried=record.get("carry",false);depot_turned=record.get("turned",false);gate_passed=record.get("passed",false)
	if ferry_story and not record.has("shore_revision") and stage=="drive":
		pos=land.migrate_old_lane(pos)
	if ferry_story and stage=="drive" and int(record.get("shore_revision",0))<3:
		pos.y+=land.orchard_bend_delta(pos.x)
	if stage=="drive" and ferry_story and int(record.get("shore_revision",0))<4 and pos.x>1045.:
		pos=land.migrate_cape_lane(pos)
	if stage=="drive" and ferry_story and pos.x>land.WATCH and pos.x<land.FAR_QUAY and land.inlet.depth(land,pos)>-.8:
		# Recover pre-inlet saves formerly parked on the through road.
		pos=land.road(land.WATCH if pos.x<(land.WATCH+land.FAR_QUAY)*.5 else land.FAR_QUAY,true)
		yaw=(land.road(pos.x+2.,true)-pos).angle()
	blessing=record.get("blessing",false);learned=record.get("song",false);packed=record.get("packed",false);visited=record.get("visits",0);hp=record.get("hp",100.);elapsed=record.get("time",0.)
	first_worked=record.get("first_worked",stage not in ["opening","call"]);mountain_cup.visible=blessing
	if stage=="punt" and ferry_story:
		crossing.waiting_at_lamp=record.get("lamp_stop",false) and not crossing.lamp_claimed
		crossing.progress=clampf(record.get("punt_progress",0.),0.,1.)
		crossing.trim=clampf(record.get("punt_trim",0.),-5.,5.)
		if record.has("shore_revision"):
			crossing.start=record.get("punt_start",crossing.start)
		else:
			crossing.start=crossing.plan(land,0.)
	if stage not in ["opening","call","yard","silence","drive","punt","dock","ring","arrival","ledger","invite"]:stage="yard"
	if stage=="yard":
		girl.position=SMITH_REST+Vector3(-1.70,0,.91)
		girl.rotation.y=.98
	if stage in ["ring","arrival","ledger","invite"]:
		pos=land.road(END);yaw=0.
	if stage not in ["opening","call","yard"]:attach_bed()
	truck.position=land.surface(pos);truck.rotation.y=-yaw;worker.position=land.surface(porter) if stage in ["yard","opening"] else worker.position
	if return_trip and record.get("from_quay",false):pos=land.road(END-18.,false,-2.85)
	if return_trip or stage in ["ring","arrival","ledger","invite"]:
		port_crane.park(true)
		mount_bell()
		if return_trip:worker.hide()
	layby.recover(self,record.get("on_shoulder",false))
	checkpoint_at=pos

func switch(next:String)->void:
	if next!="drive":tailwind=0.;engine_note.stop();wind_tapes.set_wind(0.,0.)
	if stage=="opening":
		land.apprentice.global_position=land.frame.global_position+SMITH_REST
		land.apprentice.rotation.y=.54
		girl.position=SMITH_REST+Vector3(-1.70,0,.91)
		girl.rotation.y=.98
		for limb in ["ArmL","ArmR","LegL","LegR"]:girl.get_node(limb).rotation=Vector3.ZERO
		worker.get_node("ArmR").rotation.z=0.
		land.apprentice.get_node("ArmR").rotation.z=0.
		freight.body.rotation=Vector3.ZERO
		freight.body.position=Vector3.ZERO
	stage=next;age=0.;song_beat=-1;phrase_left=0.;save();update_hud()
func tell(words:String,seconds:=4.,priority:=1)->void:
	if phrase_left>0. and phrase_priority>priority:return
	phrase=words;phrase_left=seconds;phrase_priority=priority;update_hud()
func one_shot(i:int,pitch:=1.,gain:=-2.)->void:
	tone.stream=tracks[i];tone.pitch_scale=pitch;tone.volume_db=gain;tone.play()
func attach_bed()->void:
	if freight.get_parent()!=truck:freight.reparent(truck,false)
	freight.position=Vector3(-1.42,1.27,0);freight.rotation=Vector3.ZERO;worker.hide();carried=false;yoke.show();audio.set_scene("road")
func mount_bell()->void:
	if freight.get_parent()!=land.harbor_frame:freight.reparent(land.harbor_frame,false)
	freight.position=Vector3.UP*2.83;freight.rotation=Vector3.ZERO;yoke.hide();worker.show();worker.position=land.harbor_frame.global_position+Vector3(-2,0,-1);audio.set_scene("road" if return_trip else "yard")
func near(point:Vector2,r:float)->bool:return pos.distance_squared_to(point)<r*r
func action()->void:
	if crossing_region:return
	if stage=="punt":
		if crossing.alongside() and not crossing.lamp_claimed:
			crossing.mount_lamp(truck,true);audio.play_cue("buckle");save()
			tell("守塔人：挂牢了！你往港里开，路边的引灯认得这点火。",4.)
		return
	if at_canal_exit():
		crossing_region=true;speed=0.;velocity=Vector2.ZERO;chassis.reset()
		save();canal_turnoff.emit();return
	if tool_roll.use(self) or layby.use(self):return
	if at_mill_turnoff():
		speed=0.;velocity=Vector2.ZERO;chassis.reset()
		mill_stop=true;save();mill_turnoff.emit();return
	if return_trip and stage=="drive":return
	match stage:
		"opening":
			if lookout_seen:
				first_worked=true;switch("yard");tell("女孩：我替你盯着红帆。下山拐进旧渡湾，爷爷会教你怎么叫我爸。哎，当心门柱！",6.2)
			else:switch("call")
		"call":
			first_worked=true;switch("first_drop");one_shot(0,.94,-3.)
		"first_drop":
			if age>=1.:switch("yard")
		"silence":
			if age>=1.35:switch("drive")
		"camp_talk":
			packed=true;audio.play_cue("buckle");switch("drive");tell("车上的钟垫好了。到了山口，可以停车把陶片送回去。",5.)
		"invite":
			if boarding_age<0.:
				boarding_age=0.;audio.play_cue("page")
		"yard":
			if yard_chat_age >= 0.0:
				return
			if can_ask_about_sail():
				yard_chat_age=0.0
				tell("女孩：我爸那块帆以前是白的。我娘说，海上那么多白帆，凭什么你一招手我就得认出你来？",7.0)
			elif not carried and porter.distance_to(Vector2(-3,-5))<2.7:
				carried=true;audio.play_cue("grab");one_shot(0,.82,-13.);tell("师傅：门窄。把钟杠转个向，一头先进。",5.);save()
			elif carried and gate_passed and porter.x>=3.6 and absf(porter.y)<1.5:
				attach_bed();switch("silence");phrase_left=0.
		"drive":
			if return_trip:return
			if absf(speed)>3.2:tell("慢下来再和路边的人说话。",1.6);return
			if near(land.road(END),15.):request_dock()
			elif near(land.road(coast.HORN,false,6.6),18.) and packed and not blessing:
				speed=0.;velocity=Vector2.ZERO;porter=pos+Vector2(-1.2,1.85);worker.show();clay_piece.show();switch("altar");tell("陶耳缺了一角。把手里的陶片装回去试试。" ,4.5)
			elif ferry_story and learned and near(land.road(land.WATCH,true,8.6),18.):
				crossing.waiting_at_lamp=false;crossing.start=pos;crossing.progress=0.;crossing.trim=0.;velocity=Vector2.ZERO;speed=0.;switch("punt")
			elif near(land.road(land.WATCH,true,8.6),18.) and not learned:
				speed=0.;velocity=Vector2.ZERO;lesson_hits=0;lesson_hold=-1.;answer_time=-1.;lesson_assist=false;switch("listen")
			elif near(land.road(land.CAMP,true,10.),16.) and not packed:
				speed=0.;velocity=Vector2.ZERO;switch("camp_talk")
		"altar":
			if close_to_ear():
				shard_start=clay_piece.global_transform;fitting_start=worker.global_position
				blessing=true;mountain_cup.show();audio.play_cue("snap");switch("inlay")
		"listen":
			if age>3.3 and answer_time<0.:
				lesson_assist=true;answer_time=0.;tell("老渡工：来，你扶着杯底。咱爷俩一块儿叫他。" ,3.)
		"dock":request_dock()
		"ring":
			switch("arrival");one_shot(4 if learned else 0)
		"ledger":settle(false)

func port_impact_loss()->float:
	return minf(hp,minf(12.,rig.damage*.32))

func request_dock()->void:
	if ferry_story and not learned:
		tell("铜匠：雾里谁都认不出这口新钟。你从山口转下旧渡湾，跟红帆他爹学那三声，我给你留着吊位。",7.)
		return
	if hp<30.:
		hp=43.;rigging_repaired=true;port_crane.receiver.repair(self);save()
		tell("铜匠：先别吊！这条缝得铆住。四枚工钱我记运单上了，你搭把手，扶稳。",5.5)
		return
	var berth:=land.road(END)
	var gap:=pos.distance_to(berth)
	if gap<.08 and absf(wrapf(yaw,-PI,PI))<.05:
		begin_crane()
		return
	berth_origin=pos
	berth_heading=yaw
	# A truck facing down the quay can roll straight under the hook. For a
	# reverse or crosswise arrival, cut across the crew's parking manoeuvre.
	var rolls:=pos.x<=END and absf(pos.y)<2.2 and cos(yaw)>.78
	berth_travel_time=clampf(gap/3.1,.72,3.7) if rolls else 0.
	speed=0.;velocity=Vector2.ZERO
	switch("berthing")

func berth_truck(dt:float)->void:
	var destination:=land.road(END)
	var travel:=smoothstep(0.,berth_travel_time,age) if berth_travel_time>0. else (1. if age>=.24 else 0.)
	var before:=pos
	pos=berth_origin.lerp(destination,travel)
	yaw=lerp_angle(berth_heading,0.,travel)
	truck.position=land.surface(pos);truck.rotation.y=-yaw
	truck.rotation.x=lerpf(truck.rotation.x,0.,1.-exp(-dt*7.))
	truck.rotation.z=lerpf(truck.rotation.z,0.,1.-exp(-dt*7.))
	freight.position.z=slip*.78*(1.-travel)
	freight.rotation.x=swing*.36*(1.-travel)
	for wheel in wheels:wheel.rotation.z-=pos.distance_to(before)/.52
	if berth_travel_time==0.:
		fade.modulate.a=smoothstep(0.,.22,age)*(1.-smoothstep(.26,.53,age))
	if age>=maxf(berth_travel_time,.55):
		fade.modulate.a=0.
		begin_crane()

func begin_crane()->void:
	speed=0.;velocity=Vector2.ZERO;pos=land.road(END);yaw=0.;truck.position=land.surface(pos);truck.rotation=Vector3.ZERO;freight.position=Vector3(-1.42,1.27,0);freight.rotation=Vector3.ZERO
	rig=port_crane
	rig.take_load();port_tackle.wait_at_block(worker);switch("crane")
func settle(buy:bool)->void:
	if finished_view or stage!="ledger":return
	finished_view=true
	completed.emit(learned,hp,buy and not fitted and not previously_paid);switch("invite");phrase_left=0.
func _input(ev:InputEvent)->void:
	if ev is InputEventMouseButton and ev.pressed and ev.button_index==MOUSE_BUTTON_LEFT and stage=="drive" and not return_trip and not layby.outside and rope_grip.available(slip/BELL_RAIL,speed,catch_left,brace_left) and not pause_panel and not waybill.visible:
		rope_grip.take();catch_left=0.;brace_left=Catch.DURATION;swing_v*=.35
		tag_text="扶住了";tag_time=1.05;audio.play_cue("grab")
		get_viewport().set_input_as_handled();return

func _unhandled_input(ev:InputEvent)->void:
	if stage=="opening" and not pause_panel and ev is InputEventKey and ev.keycode!=KEY_ESCAPE:
		if ev.pressed and ev.keycode in [KEY_E,KEY_SPACE]:
			var fresh:bool=not ev.echo and elapsed-last_open_press>.55
			last_open_press=elapsed
			if fresh and ev.keycode==KEY_SPACE and age>=INVITATION_AT and not lookout_seen:
				lookout_seen=true;lookout_age=0.;one_shot(0,.92,-4.);update_hud()
			elif fresh and ev.keycode==KEY_E and lookout_seen and lookout_age>=ACCEPT_AT:
				first_worked=true;worker.show();switch("yard");tell("师傅：当心手，铜边儿凉。先去湾里找老渡工。他儿子在雾里只认家里的船号。",2.5)
		get_viewport().set_input_as_handled();return
	if ev is InputEventKey and ev.pressed and not ev.echo and boarding_age<0.:
		if ev.keycode==KEY_TAB and not pause_panel and stage!="ledger":
			lesson_hold=-1.
			waybill.visible=not waybill.visible;audio.play_cue("page");guide.visible=not waybill.visible
			update_hud();bell_tag.visible=false
			if waybill.visible:waybill.queue_redraw()
			get_viewport().set_input_as_handled();return
		if waybill.visible and ev.keycode in [KEY_ESCAPE,KEY_E]:
			waybill.hide();guide.show();update_hud();get_viewport().set_input_as_handled();return
	if waybill.visible:return
	if ev is InputEventKey and ev.keycode==KEY_SPACE and not ev.pressed and stage=="listen" and lesson_hold>=0. and not pause_panel:
		var held:=age-lesson_hold;lesson_hold=-1.;last_knock=age
		if answer_time<0.:
			if (lesson_hits<2 and held<=.48) or (lesson_hits==2 and held>=.42):
				lesson_hits+=1;one_shot(0,1.17 if lesson_hits<3 else .79,-6.)
				if lesson_hits==3:answer_time=0.;tell("老渡工：哎，就是它。隔着门板我都认得。" ,4.)
			else:
				var correction:="老渡工：前头那两下轻些。来，听我的。" if lesson_hits<2 else "老渡工：这一下收早啦。让它再响一会儿。"
				replay_cup()
				tell(correction,3.3)
		get_viewport().set_input_as_handled();return
	if not ev is InputEventKey or not ev.pressed or ev.echo:return
	if boarding_age>=0.:get_viewport().set_input_as_handled();return
	match ev.keycode:
		KEY_ESCAPE:
			if pause_panel:pause_panel=false
			else:pause_panel=true;lesson_hold=-1.;save()
			update_hud()
		KEY_B:
			if pause_panel or stage=="invite":save();left_dock.emit(0)
		KEY_E:
			if pause_panel:pause_panel=false;update_hud()
			elif stage=="call":
				first_worked=true;switch("yard");tell("师傅：我来敲。你把铜钟抬上车，港口等着用。" ,3.)
			else:action()
		KEY_R:
			if stage=="listen" and not pause_panel and answer_time<0.:
				replay_cup()
		KEY_Q:
			if not pause_panel and stage=="invite":begin_return_trip()
			elif not pause_panel and stage=="yard" and carried:
				depot_turned=not depot_turned;audio.play_cue("foot");phrase_left=0.;save();update_hud()
			elif not pause_panel and stage=="ledger" and not previously_paid and not fitted:settle(true)
		KEY_SPACE:
			if not pause_panel and stage=="opening" and (lookout_age<0. or lookout_age>3.9):
				lookout_seen=true;lookout_age=0.;one_shot(0,.92,-4.);update_hud()
			elif not pause_panel and stage=="call":action()
			elif not pause_panel and stage=="drive" and not return_trip and not layby.outside and echo_age>2.6:call_echo()
			elif not pause_panel and stage=="listen" and age>=3.3 and answer_time<0.:lesson_hold=age
			elif not pause_panel and stage=="crane":rig.release()
	get_viewport().set_input_as_handled()

func cup_demo_time()->float:
	if lesson_assist and answer_time>=0.:return (answer_time-CUP_ASSIST_LEAD)*CUP_ASSIST_PITCH
	return age

func replay_cup()->void:
	age=0.
	lesson_hits=0
	lesson_hold=-1.
	last_knock=-10.
	song_beat=-1
	phrase_left=0.

func call_echo()->void:
	echo_age=0.;echo_return=false;reply_at=.65
	var nearest:=INF;var index:=-1
	for i in land.beacon_points.size():
		if land.beacon_points[i].x<pos.x+3.:continue
		var d:=pos.distance_to(land.beacon_points[i])
		if d<nearest:nearest=d;index=i
	echo_goal=land.beacons[index].global_position if index>=0 else land.harbor_frame.global_position;echo_pitch=.86 if nearest<180. else .71
	one_shot(0,1.,-5.);encounters.on_echo()
	if pos.x>1224.:
		echo_goal=land.harbor_frame.global_position+Vector3.UP*2.
		if pos.x<fog_reach-205.:fog_reach=pos.x
		fog_origin=pos.x;fog_path=pos
		for i in coast.fog_x.size():
			if coast.fog_x[i]>pos.x+6.:
				echo_goal=coast.foglights[i].global_position
				reply_at=.22+(coast.fog_x[i]-pos.x)/108.
				break
	if nearest>190. and pos.x<=1224.:
		echo_goal=land.surface(land.road(clampf(pos.x+46.,0.,END),old_road))+Vector3.UP*3.;echo_pitch=.74
	if ferry_story and not learned and pos.x>=land.FORK-46. and pos.x<land.JOIN and not old_road:
		var fork:Vector2=land.road(land.FORK+55.,true) if pos.x<land.FORK+45. else land.bay_lane[2]
		echo_goal=land.surface(fork)+Vector3.UP*3.;echo_pitch=1.12
	if near(land.road(land.WATCH,true,8.6),90.) and not learned:
		echo_goal=land.cup.global_position;echo_pitch=1.24
func echo_tick(dt:float)->void:
	echo_age+=dt
	if stage=="drive" and pos.x>1224. and crossing.lamp_claimed:
		fog_reach=maxf(fog_reach,pos.x+85.)
	if stage=="drive" and pos.x>1224.:
		mist_wait+=dt
		if fog_origin>0.:
			fog_reach=maxf(fog_reach,minf(fog_origin+205.,fog_origin+maxf(0.,echo_age-.22)*108.))
	if echo_age<2.45:
		if echo_age>reply_at and not echo_return:
			echo_return=true;reply.global_position=echo_goal;reply.stream=tracks[1 if echo_pitch>1. else 0];reply.pitch_scale=echo_pitch;reply.play()
		for i in rings.size():
			var u:float=echo_age-.17*i
			rings[i].visible=u>0 and u<1.6
			if rings[i].visible:
				var at:=truck.global_position+Vector3.UP*1.15 if u<reply_at else echo_goal
				if stage=="drive" and pos.x>1224. and fog_origin>0. and u<reply_at:
					var travel:=smoothstep(.0,reply_at,u)
					var following:=land.road(lerpf(fog_origin,echo_goal.x,travel),false,5.6)
					var surface:=land.surface(fog_path.lerp(following,travel))
					at=surface+Vector3.UP*lerpf(1.7,2.08,travel)
					rings[i].scale=Vector3.ONE*(.48+sin(PI*travel)*.54)
				else:rings[i].scale=Vector3.ONE*(.55+fmod(u,.66)*(2.3 if stage=="drive" and fog_origin>0. else 9.))
				rings[i].global_position=at
	else:
		for r in rings:r.hide()
func can_ask_about_sail()->bool:
	if stage!="yard" or carried or heard_red_sail or yard_chat_age>=0. or porter.distance_to(Vector2(-3,-5))<2.7:
		return false
	var girl_at:=Vector2(girl.global_position.x,girl.global_position.z)
	return porter.distance_to(girl_at)<2.0

func yard_tick(dt:float,input:Vector2)->void:
	if yard_chat_age>=0.:
		if input.length_squared()>.01:
			yard_chat_age=-1.
			phrase_left=0.
		else:
			var previous:=yard_chat_age
			yard_chat_age+=dt
			if previous<7. and yard_chat_age>=7.:
				tell("师傅：染帆那天，她爹两只手都是红的。上我这儿借火，吓我一跳。",5.5)
				heard_red_sail=true
				save()
			if yard_chat_age>=12.5:yard_chat_age=-1.
	# The fixed camera is on the south side, so screen-up runs toward negative Z.
	var next:=porter+Vector2(input.x,-input.y).limit_length(1.)*dt*(2.45 if carried else 3.7)
	next=next.clamp(Vector2(-9,-11),Vector2(9,5))
	var crossing:=minf(porter.x,next.x)<-.24 and maxf(porter.x,next.x)>-.77
	if crossing:
		var gap:=1.19 if not carried else (.95 if depot_turned else 0.)
		if absf(next.y+5.)>gap or (carried and not depot_turned):
			if absf(porter.x+.50)>.25:next.x=porter.x
			else:next.y=porter.y
			if carried and not gate_passed:tell("钟杠卡住了。按 Q，把长的一头转进门。" ,1.4)
		elif next.x>-.30 and carried and not gate_passed:gate_passed=true;phrase_left=0.;save()
	if next.x>4.52 and absf(next.y)<1.5:next.x=minf(porter.x,4.52)
	move_porter(next,dt,carried)
	if absf(porter.y)<1.23:worker.position.y+=clampf((porter.x-1.)/3.5,0.,1.)*1.09
	if carried:
		freight.global_position=worker.global_position+Vector3.UP*.69+worker.transform.basis.z*.56;freight.rotation.y=lerp_angle(freight.rotation.y,PI*.5 if depot_turned else 0.,1.-exp(-dt*10.))


func move_porter(next:Vector2,dt:float,holding:bool)->void:
	var travel:=next-porter
	var distance:=travel.length()
	rotation_walk+=distance*(3.2 if holding else 2.65)
	var strength:=clampf(distance/maxf(.001,dt*2.2),0.,1.)
	var stride:=sin(rotation_walk)*strength
	if distance>.0001:
		worker.rotation.y=rotate_toward(worker.rotation.y,atan2(travel.x,travel.y),dt*19.)
	var ease:=1.-exp(-dt*20.)
	worker.get_node("LegL").rotation.x=lerpf(worker.get_node("LegL").rotation.x,-stride*.49,ease)
	worker.get_node("LegR").rotation.x=lerpf(worker.get_node("LegR").rotation.x,stride*.49,ease)
	worker.get_node("ArmL").rotation.x=lerpf(worker.get_node("ArmL").rotation.x,-.94 if holding else stride*.35,ease)
	worker.get_node("ArmR").rotation.x=lerpf(worker.get_node("ArmR").rotation.x,-.94 if holding else -stride*.35,ease)
	porter=next
	worker.position=land.surface(porter)

func ear_foot()->Vector2:
	return Vector2(coast.jar.global_position.x-1.04,coast.jar.global_position.z+.89)

func close_to_ear()->bool:
	return porter.distance_to(ear_foot())<1.66

func drive_tick(dt:float,throttle:float,steer:float)->void:
	if ferry_story and absf(pos.x-land.WATCH)<120.:
		land.inlet.signal_lights(3 if learned else 0,elapsed)
	var forward:=Vector2.from_angle(yaw)
	var track:=land.road_dist(pos)
	var slope:float=land.ground(pos+forward*.5)-land.ground(pos-forward*.5)
	var loose:=smoothstep(3.5,8.,track)
	var road_heading:Vector2=land.road(pos.x+3.,old_road)-land.road(pos.x-3.,old_road)
	var alignment:=absf(forward.dot(road_heading.normalized()))
	var open_run:=smoothstep(5.,8.,speed)*smoothstep(.94,.995,alignment)*(1.-loose)
	var draft_target:=open_run if throttle>.75 and absf(steer)<.2 else 0.
	tailwind=move_toward(tailwind,draft_target,dt*(.48 if draft_target>tailwind else 1.8))
	var paved_top:=11.8 if return_trip else 9.35
	var top:=lerpf(paved_top,5.25,loose)+tailwind*(2.8 if return_trip else 1.9)
	var previous:=speed
	var force:=4.7 if return_trip else 2.95
	if speed>0. and throttle>0.:
		force*=lerpf(1.22,.48,smoothstep(top*.34,top,speed))
	elif speed*throttle<0.:
		force=11.8 if return_trip else 8.0
	elif throttle==0.:
		force=.85+loose*.65+absf(speed)*.057
	var target:=top*throttle if throttle>=0. else 3.*throttle
	speed=move_toward(speed,target,force*dt)
	if absf(previous)>.22 or throttle!=0.:
		speed=maxf(-3.,speed-slope*3.3*dt)
	chassis.pitch=lerpf(chassis.pitch,clampf((speed-previous)/maxf(dt,.001)*.012,-.079,.046),1.-exp(-dt*5.))
	var corner_grip:=lerpf(1.30,.98 if return_trip else .83,smoothstep(4.,11.,absf(speed)))
	steer_rate=chassis.steer(dt,steer,speed)*corner_grip;yaw+=steer_rate*dt
	forward=Vector2.from_angle(yaw)
	wind=smoothstep(land.FORK,land.FORK+190.,pos.x)*(1.-smoothstep(land.JOIN-230.,land.JOIN,pos.x))*(.28+.72*pow(maxf(0.,sin(elapsed*.72)),2.))
	old_road=absf(pos.y-land.branch(pos.x))+.5<absf(pos.y-land.center(pos.x))
	var band:=clampi(roundi(pos.x/END*100.),0,100)
	driven_sections[band]|=2 if old_road else 1
	if old_road:wind*=.16
	velocity=chassis.roll(dt,forward,speed,loose,false)+Vector2(0,wind*1.2)*minf(absf(speed)*.25,1.)
	var before:=pos
	var next:=pos+velocity*dt
	if road_traffic.blocks_move(pos,next,yaw):
		speed=move_toward(speed,0.,dt*40.);velocity*=.20;chassis.velocity=velocity
	elif land.vehicle_clear(next,yaw) and not preload("res://bell_channel_bridge.gd").blocks(land,pos,next,yaw):pos=next
	else:
		if absf(speed)>3. and hit_lock<=0.:
			if not return_trip:hp=maxf(0.,hp-(2.+absf(speed)*.66)*(.68 if packed or fitted else 1.))
			hit_lock=1.6;shake=.32;audio.play_cue("bonk")
			if not return_trip:tell("撞上路边障碍　·　钟身遭到冲击",2.)
		speed=move_toward(speed,0.,dt*40.);velocity*=.25;chassis.velocity=velocity
	swing_v+=(-swing*6.6-swing_v*2.5-steer_rate*speed*.31+wind*1.9)*dt
	swing=clampf(swing+swing_v*dt,-.75,.75)
	var bank:float=land.crossfall(pos.x)*cos(yaw)
	var downhill_slide:float=-bank*1.25*smoothstep(2.8,6.8,absf(speed))
	if not return_trip:track_bell(dt,(swing*.55+wind*.22)*minf(absf(speed)/4.,1.)+downhill_slide)
	if not return_trip and rope_grip.tick(slip/BELL_RAIL,speed,catch_left,brace_left,pos.distance_to(before)):audio.play_cue("buckle")
	wind_tapes.set_wind(speed,tailwind)
	cab_cover.set_draught(absf(speed)*.52+tailwind*4.)
	var revs:=clampf(absf(speed)/paved_top,0.,1.)
	var shift:=smoothstep(.33,.43,revs)-smoothstep(.43,.52,revs)
	var pitch_target:=.69+.59*revs-.19*shift+.075*maxf(throttle,0.)
	engine_note.pitch_scale=lerpf(engine_note.pitch_scale,pitch_target,1.-exp(-dt*5.))
	engine_note.volume_db=-23.+5.*absf(throttle)+2.*revs
	if not engine_note.playing:engine_note.play()
	for w in wheels:w.rotation.z-=speed*dt/.52
	truck.position=land.surface(pos);truck.rotation.y=-yaw
	truck.rotation.z=lerp_angle(truck.rotation.z,atan(slope)+chassis.pitch,1.-exp(-dt*5.))
	truck.rotation.x=lerpf(truck.rotation.x,swing*.11-bank+.033*steer_rate*chassis.slip,1.-exp(-dt*4.))
	if not return_trip:freight.position=Vector3(-1.42,1.27,slip*.78);freight.rotation.x=swing*.36
	wheel_traces.update(dt,pos.distance_to(before),2 if loose>.5 else (1 if chassis.slip>.68 else 0))
	if not crossing_region and Junction.crossed(mill_spur,before,pos):
		crossing_region=true;rolling_mill=true;mill_stop=true;speed=0.;velocity=Vector2.ZERO
		save();mill_turnoff.emit();return
	if not crossing_region and return_trip and Junction.crossed(canal_spur,before,pos):
		crossing_region=true;rolling_canal=true;speed=0.;velocity=Vector2.ZERO;save();canal_turnoff.emit();return
	if return_trip:
		encounters.tick_herd(dt)
		encounters.tick_ford(dt)
		encounters.update_birds(elapsed,pos.x)
		if pos.distance_to(checkpoint_at)>85.:save()
		if near(land.road(END),12.) and absf(speed)<1.2:
			return_trip=false;speed=0.;switch("invite");mount_bell()
		return
	encounters.tick(dt)
	if pos.distance_to(checkpoint_at)>85.:save()
	var region:=land.region(pos.x)
	if region!=last_region:
		last_region=region
		if region==1:one_shot(1,1.12,-12.)
		var lines:=["白帆港在山下。沿车辙走，过了山口就能看见海。","刚才的钟声停了，山那边怎么还响了一下？","岔口外侧的车辙往旧渡湾下。红帆的老船主住在水边。","两条路在这里会合了。翻过前面那座山就是海。","起雾了。远处的石耳，朝着山脚的钟。"]
		tell(lines[region],4.,0)
	if pos.x>59. and pos.x<84. and not (visited&8):
		visited|=8;tell("前面是斜坡。松油门更稳，绑带绷紧时点左键扶住钟。",6.,1)
	if pos.x>land.FORK-95. and pos.x<land.FORK and not (visited&1):
		visited|=1;tell("师傅：看见红布没？顺那条路下湾。老头子茶杯不离手，远远听见他敲杯沿，你就到了。" if ferry_story and not learned else "师傅：赶时间就沿白石桩翻山。要垫钟，认帆匠的红布。",6.)
	if ferry_story and not learned and not old_road and absf(pos.x-(land.BAY_ENTRY-31.))<12. and not (visited&32):
		visited|=32;tell("帆匠：要找敲杯子的？别掉头！前头木牌旁边有道坡，拐下去就是他那条船。",6.)
	if near(land.road(land.WATCH,true,8.6),55.) and not (visited&2):
		visited|=2;cup_call.play();cup_age=0.;save()
	elif not learned and near(land.road(land.WATCH,true,8.6),38.) and cup_age>9.:
		cup_call.play();cup_age=0.
	if near(land.road(END),13.) and absf(speed)<1.2 and (not ferry_story or learned):
		speed=0.;velocity=Vector2.ZERO;switch("dock")
func track_bell(dt:float,drift:float)->void:
	var side:=int(signf(drift))
	if catch_side!=0:
		catch_left=maxf(0.,catch_left-dt)
		if absf(drift)<.07:catch_calm+=dt
		else:catch_calm=0.
		if brace_left<=0. and catch_left<=0. and (catch_calm>.25 or drift*catch_side<-.075):
			catch_side=0;catch_calm=0.;catch_hit=false
	var remaining:=BELL_RAIL-slip*side
	var peril:=Catch.reaches_rail(remaining,absf(drift),0.,.055)
	var pushing_rail:=remaining<=.007 and absf(drift)>.095
	if catch_side==0 and absf(speed)>.5 and (peril or pushing_rail):
		catch_side=side;catch_left=Catch.WINDOW if first_catch_seen else 1.05
		first_catch_seen=true
	if brace_left>0.:
		slip=move_toward(slip,0.,Catch.grip_step(minf(dt,brace_left)));brace_left=maxf(0.,brace_left-dt)
	else:
		slip=clampf(slip+drift*dt,BELL_RAIL*-1.,BELL_RAIL)
	if catch_left<=0. and not catch_hit and absf(slip)>=BELL_RAIL-.002 and drift*slip>.065:
		var loss:=.9 if packed or fitted else 1.55
		hp=maxf(0.,hp-loss);catch_hit=true;catch_side=side
		audio.play_cue("bonk");tag_text="撞到护栏";tag_time=1.4

func physics_input()->Vector2:
	return Vector2(float(Input.is_physical_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_physical_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT)),float(Input.is_physical_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))-float(Input.is_physical_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN)))
func _physics_process(dt:float)->void:
	if pause_panel or waybill.visible:engine_note.stop();return
	if boarding_age>=0.:
		boarding_age+=dt
		fade.modulate.a=smoothstep(.05,.63,boarding_age)
		if boarding_age>=.72:
			boarding_age=-1.;take_ferry=true;left_dock.emit(0);return
	elapsed+=dt;age+=dt;phrase_left=maxf(0.,phrase_left-dt);hit_lock=maxf(0.,hit_lock-dt);tag_time=maxf(0.,tag_time-dt);shake=maxf(0.,shake-dt)
	var input:=physics_input()
	if ferry_story:crossing.animate(elapsed)
	match stage:
		"opening":
			if lookout_age>=0.:lookout_age+=dt
			if age>4.05 and song_beat<0:one_shot(0,.96,-4.);song_beat=0
			if age>6.4 and song_beat==0:
				yard_sound(2,lift.loads[0].global_position,-3.);song_beat=1
		"call":pass
		"first_drop":
			if age>.73 and song_beat<0:one_shot(0,1.23,-11.);yard_sound(1,lift.drum.global_position,-4.);song_beat=0
			if age>2.86 and song_beat==0:yard_sound(2,lift.loads[0].global_position,-2.);song_beat=1
			if age>3.26:switch("yard");tell("师傅：你来抬吧。这口钟，今晚得送到白帆港。",6.)
		"silence":
			if age>.60 and song_beat<0:yard_sound(0,land.frame.global_position+Vector3.UP*1.9,2.);song_beat=0

		"yard":yard_tick(dt,input)
		"altar":
			var altar_pt:=land.road(coast.HORN,false,6.6)
			var target:=porter+Vector2(input.x,-input.y).limit_length(1.)*dt*3.4
			var pedestal:=Vector2(coast.jar.global_position.x,coast.jar.global_position.z)
			if target.distance_to(pedestal)<1.04:
				var normal:Vector2=(porter-pedestal).normalized()
				target=pedestal+normal*1.04
			move_porter(target if target.distance_to(altar_pt)<24. else porter,dt,true)
		"inlay":
			var u:=smoothstep(.15,.98,age)
			worker.position=fitting_start.lerp(land.surface(ear_foot()),smoothstep(0.,.67,age))
			var towards:=coast.jar.global_position-worker.global_position
			worker.rotation.y=rotate_toward(worker.rotation.y,atan2(towards.x,towards.z),dt*9.)
			clay_piece.global_transform=shard_start.interpolate_with(coast.jar.global_transform,u)
			clay_piece.global_position+=Vector3(0,.16,.18)*sin(PI*u)
			if age>.98 and song_beat<0:one_shot(0,1.28,-7.);song_beat=0
			if age>1.52:clay_piece.hide();switch("mountain")
		"mountain":
			if age>.58 and song_beat<0:yard_sound(0,land.frame.global_position,0.);song_beat=0
			if age>1.05 and song_beat==0:yard_sound(3,mountain_cup.global_position,-2.);yard_sound(1,lift.drum.global_position,-5.);song_beat=1
			if age>2.83 and song_beat==1:yard_sound(2,lift.loads[1].global_position,-3.);song_beat=2
			if age>3.93:worker.hide();switch("drive");tell("师傅敲木架，陶耳把声音送到了对坡。第二篮也到地了。" ,4.)
		"drive":
			if layby.outside:
				engine_note.stop();tailwind=0.;wind_tapes.set_wind(0.,0.);cab_cover.set_draught(0.);layby.tick(self,dt,input)
			else:drive_tick(dt,input.y,input.x)
		"punt":crossing.steer(self,dt,input)
		"berthing":berth_truck(dt)
		"listen":
			if song_beat<0:one_shot(1,1.,-4.);song_beat=0
			if ferry_story:
				var lit:=lesson_hits if answer_time<0. else (clampi(int(answer_time*2.8),0,3) if lesson_assist else 3)
				land.inlet.signal_lights(lit,elapsed+age)
			var beat_clock:=cup_demo_time()
			var pulse:=signal_pulse(beat_clock,.38,1.04)
			land.cup.rotation.x=.21*pulse if lesson_hold<0. else .12*sin(age*12.)
			if answer_time>=0.:
				var before:=answer_time
				answer_time+=dt
				if lesson_assist and before<CUP_ASSIST_LEAD and answer_time>=CUP_ASSIST_LEAD:
					one_shot(1,CUP_ASSIST_PITCH)
				if answer_time>2.8:
					if lesson_assist:
						worker.hide();worker.get_node("ArmR").rotation=Vector3.ZERO
					learned=true;switch("drive");tell("老渡工：赶时间就回红棚拐上坡。你要是担心港里起雾，把车开上来，我带你去对岸借盏灯。",6.)
		"crane":
			if rig.phase=="mount":
				var before:float=port_tackle.elapsed
				var secured:=port_tackle.lift(dt,freight,worker)
				rig.unload_cushion(port_tackle.to_local(freight.global_position).y-port_tackle.landed.y)
				if before<.58 and port_tackle.elapsed>=.58:yard_sound(1,freight.global_position,-6.)
				if secured:
					port_crane.park(true);rig=null
					mount_bell();switch("ring")
			elif rig.phase=="recover":
				if rig.recover(dt):
					port_crane.park(false);rig=null;attach_bed();switch("dock")
					tell("铜匠：这条缝新裂的。别紧绳，我先给它铆起来。" if hp<30. else "铜匠：收回来了。歇口气再吊，这回让钟影落进布垫里。",5.0)
			elif rig.tick(dt,input.x):
				hp-=port_impact_loss()
				if rig.alignment>1.85 or hp<30.:
					rig.begin_recovery()
					save();update_hud()
				else:
					rig.phase="mount";rig.shadow.hide();rig.contact_ring.hide();yoke.hide()
					port_tackle.start(freight);save();update_hud()
		"arrival":
			var beat:=0 if age<2.8 else (1 if age<5.5 else 2)
			if beat>song_beat:
				song_beat=beat
				if beat==1:
					reply.global_position=coast.skiff.global_position if learned else land.ferry.global_position
					reply.stream=tracks[2 if learned else 3];reply.pitch_scale=1.;reply.volume_db=-4.;reply.play()
					if not learned:tell("领港人：岸上接一把！这绳子吃水，沉！",3.0)
				elif beat==2:
					if learned:
						tell("渡工女儿：爸！妈说得对吧？染红了，我一眼就认得！" if heard_red_sail else "渡工女儿：爸！我在这儿呢！你往岸上看！",3.28)
					else:
						tell("领港人：哎，亏得有这钟。上回我在雾里喊了半天，喊的是块石头！" if hp>=90. else "领港人：雾里就听见这钟，还有我自己牙齿打战。可算到家了。",4.6)
			if learned and age>9.05 and song_beat==2:
				song_beat=3
				tell("渡工：听你妈的准没错！哎，你往后站点儿，石头滑。" if heard_red_sail else "渡工：瞧见你了！别往前跑，湿石头上摔了我可够不着你。",4.5)
			if not learned and age>10.1 and song_beat==2:
				song_beat=3
				var report:="领港人：后头运粮的也跟上了。哈，我这嗓子今天能歇歇了！"
				if hp<60.:report="领港人：钟嗓子是哑了点。你听，后头的粮船照样应了。递根绳来！"
				if rigging_repaired:report="领港人：谁铆的钟？跟他说一声，粮船也听见了。他那四枚钱挣得值！"
				tell(report,4.8)
			if age>15.0:switch("ledger")
	if stage in ["opening","call","first_drop","yard","silence","mountain"] or (stage=="drive" and pos.x<50.):
		lift.fire_tick(dt)
		if stage=="opening":lift.animate("first_drop",maxf(0.,age-3.5),false,blessing)
		else:lift.animate(stage,age,first_worked,blessing)
	if stage=="drive" and not saw_orchard and near(land.road(248.,false,6.),27.):saw_orchard=true
	if stage=="drive" and not saw_mill_lane and near(land.road(431.,false,-9.),32.):saw_mill_lane=true
	road_walkers.tick(self,dt)
	tool_roll.tick(self,dt)
	road_traffic.tick(self,dt)
	road_motors.tick(road_traffic,get_viewport().get_camera_3d())
	echo_tick(dt);coast.animate(elapsed,pos,fog_reach,blessing and stage!="inlay",echo_age,fog_origin);pose(dt);port_crane.receiver.tick(self,dt);guide.tick(dt);tick_ui-=dt
	if tick_ui<=0.:tick_ui=.12;update_hud()

func signal_pulse(t:float,second:float,third:float)->float:
	if t<0.:return 0.
	if t<third:
		var start:=0. if t<second else second
		return 1.-smoothstep(.055,.24,t-start)
	return 1.-smoothstep(.22,.77,t-third)

func cast_tick(dt:float)->void:
	cup_age+=dt
	if stage!="listen":
		var roadside:=signal_pulse(cup_age,.38,1.04) if stage=="drive" and cup_age<2.25 else 0.
		cup_signal.visible=roadside>.06
		if cup_signal.visible:cup_signal.scale=Vector3.ONE*(1.05+.84*(1.-roadside))
		if stage=="drive" and cup_age<2.25:
			land.elder.get_node("ArmR").rotation.x=-.74-roadside*.80
			land.elder.get_node("ArmR").rotation.z=-.35-.23*roadside
	coast.skiff_bow_lamp.visible=stage!="opening"
	port_signal.get_parent().visible=stage!="opening"
	port_signal.visible=learned and stage in ["arrival","ledger","invite"]
	if port_signal.visible:
		var pulse:=signal_pulse(age-2.8,.55,1.24) if stage=="arrival" else 0.
		port_signal.scale=Vector3(.30,.36,.27)*(.45+1.55*pulse)
	var now:=elapsed
	if coast.skiff.visible and stage in ["opening","arrival","ledger","invite"]:
		var recognizes:bool=(lookout_age>1.7 and lookout_age<6.7) if stage=="opening" else learned
		var calling_back:=stage=="arrival" and learned and age>=9.05 and age<13.1
		coast.red_sail_skipper.pose.perform(dt,now,Vector2(-.18 if recognizes else .29,-.08),.46 if recognizes else -.31,calling_back)
	var smith:=land.apprentice
	if stage in ["opening","call","first_drop","silence","yard","mountain"]:
		var gesture:=smoothstep(.12,.58,age)
		var pointing:=1. if stage=="call" else (1.-smoothstep(.4,1.6,age) if stage=="first_drop" else 0.)
		var waiting:=1. if stage=="silence" else 0.
		var explaining:=stage in ["call","silence"] and age<4.7
		if stage=="opening":
			explaining=age>=13.0 and age<17.80 or lookout_age>=12.1 and lookout_age<16.45
			var sees_reply:=lookout_age>=4.8 and lookout_age<7.5
			var warns:=lookout_age>=7.5 and lookout_age<12.1
			var has_line:=age>=7.25 and age<10.8 or age>=19.2 and age<26.32
			var look_out:=smoothstep(18.0,19.3,age)*(1.-smoothstep(22.2,23.3,age))
			if warns:look_out=1.
			yard_daughter_face.perform(dt,now,Vector2(-.19+.38*look_out,-.07+.14*look_out),.65 if sees_reply else (-.64 if warns else .06),has_line or sees_reply or warns)
			girl.get_node("ArmL").rotation.x=-.14-.62*look_out
			var gathers:=smoothstep(13.24,14.43,age)*(1.-smoothstep(16.65,17.85,age))
			girl.get_node("ArmL").rotation.z=-.13-.32*look_out+.54*gathers
			girl.get_node("ArmL").rotation.x-=.41*gathers
		smith.get_node("ArmL").rotation.z=lerpf(smith.get_node("ArmL").rotation.z,-.13-1.13*pointing,1.-exp(-dt*9.))
		smith.get_node("ArmL").rotation.x=lerpf(smith.get_node("ArmL").rotation.x,-.36-.62*pointing,1.-exp(-dt*9.))
		smith.get_node("ArmR").rotation.x=-.19-waiting*.44-.68*exp(-pow((age-.55)*4.,2.))*waiting
		var checks_hands:=smoothstep(21.7,22.6,age)*(1.-smoothstep(24.1,25.0,age)) if stage=="opening" else 0.
		var reminiscing:=yard_chat_age>=7. and yard_chat_age<12.1
		var cuff_story:=smoothstep(13.54,14.17,age)*(1.-smoothstep(15.18,16.02,age)) if stage=="opening" else 0.
		if cuff_story>0.:
			var left:=smith.get_node("ArmL") as Node3D
			left.rotation.x=-.36-.59*cuff_story
			left.rotation.z=-.13-.40*cuff_story
		foreman_face.perform(dt,now,Vector2(-.64*pointing-.48*waiting,.05+.18*waiting+.32*checks_hands),.54 if reminiscing else .62*cuff_story-.65*waiting,explaining or reminiscing)
		var listening:=stage in ["call","silence"] or (stage=="first_drop" and age<.85)
		lift.hand.get_node("ArmL").rotation.x=-1.96*gesture if listening else -.92
		lift.hand.get_node("ArmL").rotation.z=-.32 if listening else -.18
		apprentice_face.perform(dt,now,Vector2(.55 if listening else -.30,.19 if listening else .43),-.6 if stage=="silence" else .47,stage=="first_drop" and age<2.4)
	if stage in ["call","yard","silence","first_drop"]:
		var chatting:=yard_chat_age>=0. and yard_chat_age<6.7
		yard_daughter_face.perform(dt,now,Vector2(.16*sin(now*.62),.03),.59 if chatting else .12,chatting)
		if yard_chat_age>=0.:
			var to_listener:=worker.global_position-girl.global_position
			girl.rotation.y=rotate_toward(girl.rotation.y,atan2(to_listener.x,to_listener.z),dt*4.)
			girl.get_node("ArmL").rotation.x=lerpf(girl.get_node("ArmL").rotation.x,-.35-.32*sin(now*3.) if chatting else -.16,1.-exp(-6.*dt))
	if stage=="listen":
		var knocking:float=signal_pulse(cup_demo_time(),.38,1.04)
		if lesson_assist and answer_time>=0.:
			worker.show()
			worker.global_position=land.elder.to_global(Vector3(-.83,0,.78))
			worker.global_rotation.y=land.elder.global_rotation.y+PI*.5
			var arm:=worker.get_node("ArmR") as Node3D
			var palm_target:=arm.get_parent_node_3d().to_local(land.cup.to_global(Vector3(-.045,-.10,.04)))
			var lifted:=Basis(Quaternion(Vector3.DOWN,(palm_target-arm.position).normalized()))
			arm.basis=Basis.IDENTITY.slerp(lifted,smoothstep(0.,CUP_ASSIST_LEAD,answer_time))
		if not lesson_assist and age-last_knock<.33:knocking=maxf(knocking,1.-smoothstep(0.,.33,age-last_knock))
		cup_signal.visible=knocking>.12;cup_signal.scale=Vector3.ONE*(.82+.14*(1.-knocking))
		land.elder.get_node("ArmR").rotation.z=-.35-.23*knocking
		land.elder.get_node("ArmR").rotation.x=-.69-knocking*.78
		land.elder.get_node("ArmL").rotation.x=-1.09
		ferryman_face.perform(dt,now,Vector2(.48,.20 if age<2. else -.03),.58,age<2.8 or (answer_time>0. and answer_time<2.))
	if stage=="camp_talk":
		land.helper.rotation.y=-.47
		land.helper.get_node("ArmR").rotation.x=-.94-.24*smoothstep(.45,1.2,age)
		sailmaker_face.perform(dt,now,Vector2(-.08,.12+.10*sin(age*2.)),.39,age<4.2 or (age>4.6 and age<10.2))
	if stage in ["opening","arrival","invite","ledger"]:
		var greeting:=stage=="arrival" and learned and age>5.
		var sea:=stage=="opening" or (stage=="arrival" and age<5.)
		daughter_face.perform(dt,now,Vector2(.53 if sea else -.10,-.12 if greeting else .05),.92 if greeting or stage=="invite" else -.76,stage=="invite" and age<5. or greeting and age<7.6)
		var answering:=stage=="arrival" and not learned and age>=2.8 and age<5.35
		var line_cast:=smoothstep(6.1,7.,age) if stage=="arrival" else 0.
		pilot_face.perform(dt,now,Vector2(.26-.52*line_cast,-.07+.14*line_cast),.58 if answering or stage=="invite" else -.47,answering or age<4.3 and stage in ["opening","invite"])

func pose(dt:float)->void:
	port_crane.quay_hand.observe(self,port_crane,dt)
	reflected_light.visible=stage in ["listen","camp_talk"] or (stage=="arrival" and learned and age>=4.32 and age<9.8)
	if reflected_light.visible:
		var sunlit:=stage!="arrival"
		var subject:Node3D=land.elder if stage=="listen" else land.helper
		if not sunlit:subject=coast.daughter if age<8.90 else opening_swell.sailor
		reflected_light.global_position=subject.global_position+subject.global_basis.z.normalized()*1.61+Vector3(-.66,1.42,0.)
		reflected_light.light_color=Color("#ffe4bb") if sunlit else Color("#bbd8d7")
		reflected_light.light_energy=.68 if sunlit else .77
	if stage!="opening" and opening_swell.visible:opening_swell.finish()
	if stage=="opening" and age<3.5:
		lift.receiver.get_node("ArmL").rotation.x=-.84-.31*sin(age*4.3)
		lift.receiver.get_node("ArmR").rotation.x=-.77+.27*sin(age*4.3)
		lift.hand.get_node("ArmR").rotation.z=.28*sin(age*4.3)
		lift.drum.rotation.z=age*1.6
		lift.loads[0].rotation.y=.11*sin(age*2.0)

	var at:Vector3;var offset:Vector3;var immediate:=not cam_started
	pilot_lamp.visible=stage=="opening" or stage=="invite"
	land.beacon_lantern.show_reply(stage,age)
	if stage not in ["opening","arrival","ledger","invite"]:coast.skiff.hide()
	var twilight:=.63*smoothstep(1040.,END,pos.x)
	if stage in ["ledger","invite"]:twilight=1.
	elif stage=="arrival":twilight+=.37*smoothstep(2.,9.,age)
	if stage=="mountain":twilight=.28
	evening(twilight)
	var in_quay_light:bool=not compatibility and pos.x>END-72. and stage in ["drive","dock","berthing","crane","ring","arrival","ledger","invite"]
	if quay_occlusion!=in_quay_light:
		quay_occlusion=in_quay_light;atmosphere.ssao_enabled=in_quay_light
	if pos.x>END-85.:
		var breeze:=0.
		if stage=="crane" and rig.phase=="carry":
			breeze=signf(rig.gust_force)*(1.-smoothstep(0.,.65,rig.gust_wait))
		coast.quay_canvas.set_shader_parameter("clock_time",elapsed)
		coast.quay_canvas.set_shader_parameter("breeze",breeze)
	var haze:=smoothstep(1112.,1368.,pos.x)*(1.-.45*smoothstep(END-80.,END,pos.x))
	# Keep enough separation between the bell and the pale buildings behind it.
	if stage in ["drive","dock","berthing","crane","ring","arrival"]:
		haze*=lerpf(1.,.31,smoothstep(END-104.,END-38.,pos.x))
	if stage=="drive" and pos.x>1224. and pos.x>fog_reach-235.:
		var road_corridor:=1.-smoothstep(7.,20.,land.road_dist(pos))
		haze*=1.-.54*smoothstep(3.,65.,fog_reach-pos.x)*road_corridor
	if stage in ["arrival","ledger","invite"]:haze*=1.-smoothstep(2.,9.,age) if stage=="arrival" else .12
	var driving_landscape := stage in ["drive", "punt", "dock", "berthing", "crane", "ring", "arrival", "ledger", "invite"]
	var clear_air := .00083 if driving_landscape else Daylight.CLEAR_DENSITY
	# Beyond the fog cape the warm stone comes back into direct raking light.
	# Keep the dense bank and the bell-cleared road intact on its approach.
	var harbor_air:=smoothstep(END-92.,END-39.,pos.x)
	haze*=1.-.57*harbor_air
	clear_air=lerpf(clear_air,.00063,harbor_air)
	var fog_limit := .0058 if sea_mist.forward_plus else .0107
	atmosphere.fog_density = lerpf(clear_air, fog_limit, haze)
	atmosphere.fog_light_color = Daylight.HAZE.lerp(Color("#b7c9d0"), haze).lerp(Color("#c4afa7"), twilight * .49)
	atmosphere.fog_sun_scatter = .072
	atmosphere.fog_sky_affect=lerpf(.12,.55,haze)
	atmosphere.fog_aerial_perspective=.27
	sea_mist.update(atmosphere, haze if driving_landscape else 0., fog_reach)
	if stage in ["arrival","ledger","invite"]:
		var landing:=smoothstep(4.9,11.,age) if stage=="arrival" else 1.
		coast.skiff.visible=learned and (stage!="arrival" or age>=2.45)
		coast.skiff.position=Vector3(22.,-.73,36.).lerp(Vector3(-3.,-.7,20.1),landing)+Vector3.UP*sin(elapsed*1.8)*.06
		var greeting:=smoothstep(4.75,5.55,age)*(1.-smoothstep(8.8,10.45,age)) if stage=="arrival" and learned else 0.
		var bounce:=sin(landing*TAU*3.0)*sin(PI*landing) if learned else 0.
		var toward_boat:=coast.skiff.position-coast.daughter.position
		var sighting:=smoothstep(4.4,5.8,age) if stage=="arrival" else 1.
		coast.daughter.rotation.y=lerp_angle(-2.1,atan2(toward_boat.x,toward_boat.z),sighting) if learned else -2.1
		coast.daughter.position=Vector3(-4.,0,10.4).lerp(Vector3(-2.,0,15.1),landing)
		coast.daughter.position.y+=absf(bounce)*.062
		coast.daughter.get_node("LegL").rotation.x=.52*bounce
		coast.daughter.get_node("LegR").rotation.x=-.52*bounce
		coast.daughter.get_node("ArmL").rotation=Vector3(-.19+.28*bounce,.0,-.13-.18*greeting)
		coast.daughter.get_node("ArmR").rotation=Vector3(-.17-1.78*greeting-.22*bounce,0.,.10+(.36+.43*sin(age*8.))*greeting)
		var father:Node3D=opening_swell.sailor
		if father and learned:
			var daughter_at_deck:=coast.skiff.to_local(coast.daughter.global_position)-father.position
			father.rotation.y=atan2(daughter_at_deck.x,daughter_at_deck.z)
			var reply_wave:=smoothstep(6.8,8.15,age)*(1.-smoothstep(9.65,10.85,age)) if stage=="arrival" else 0.
			var palm_down:=smoothstep(10.25,10.95,age)*(1.-smoothstep(12.45,13.35,age)) if stage=="arrival" else 0.
			father.get_node("ArmL").rotation=Vector3(-.18-.81*reply_wave-1.05*palm_down,0.,-.12-(2.07+.22*sin(age*7.))*reply_wave-.24*palm_down)
	mallet.visible=stage in ["opening","call","first_drop"]
	if stage=="opening":
		var holder:Node3D=worker if age>=MALLET_HANDOFF else land.apprentice
		if mallet.get_parent()!=holder.get_node("ArmR"):mallet.reparent(holder.get_node("ArmR"),false)
	elif mallet.get_parent()!=worker.get_node("ArmR"):mallet.reparent(worker.get_node("ArmR"),false)
	letter_prop.visible=stage=="invite" and learned
	if mallet.visible:
		worker.position=land.frame.global_position+Vector3(-1.04,.01,.60);worker.rotation.y=2.16
		worker.get_node("ArmR").rotation.x=-.83+.79*exp(-pow(age*4.,2.)) if stage=="first_drop" else -.9
	camp_shard.visible=stage=="camp_talk"
	felt_pad.visible=(packed or fitted) and freight.get_parent()==truck
	if stage=="inlay":
		at=coast.jar.global_position+Vector3(-.23,-.10,0);offset=Vector3(.78,.63,3.69)
	elif stage=="camp_talk":
		at=land.stations.camp.global_position+Vector3(.4,1.15,.2);offset=Vector3(-2.6,1.25,4.6)
	elif stage=="opening":
		var smith:=land.apprentice
		var entry:=smoothstep(18.3,21.8,age)
		var striking_place:=Vector3(-1.52,.02,.36)
		smith.global_position=land.frame.global_position+striking_place.lerp(SMITH_REST,smoothstep(5.0,7.25,age))
		var pass_pace:=smoothstep(20.9,23.65,age)*(1.-smoothstep(24.05,26.4,age))
		smith.global_position+=Vector3(1.69,0,.48)*pass_pace
		smith.rotation.y=lerp_angle(PI*.5,.54,smoothstep(5.0,7.25,age))
		var watches_girl:=smoothstep(7.3,8.65,age)*(1.-smoothstep(19.35,21.40,age))
		smith.rotation.y=lerp_angle(smith.rotation.y,-.93,watches_girl)
		smith.rotation.y=lerp_angle(smith.rotation.y,-PI*.5,pass_pace)
		smith.get_node("LegL").rotation.x=.25*sin(pass_pace*TAU)
		smith.get_node("LegR").rotation.x=-.25*sin(pass_pace*TAU)
		worker.visible=age>=18.3
		worker.position=land.frame.global_position+Vector3(-2.9,.02,3.5).lerp(striking_place,entry)
		worker.rotation.y=2.16
		worker.get_node("LegL").rotation.x=.47*sin(entry*TAU*3.)
		worker.get_node("LegR").rotation.x=-.47*sin(entry*TAU*3.)
		var wrist:=smith.get_node("ArmR") as Node3D
		girl.visible=age>=7.25
		var runs_in:=smoothstep(7.25,8.76,age)
		girl.position=SMITH_REST+Vector3(lerpf(-2.15,-1.24,runs_in),0,lerpf(2.53,.51,runs_in))
		girl.get_node("LegL").rotation.x=.38*sin(runs_in*TAU*2.)
		girl.get_node("LegR").rotation.x=-.38*sin(runs_in*TAU*2.)
		girl.position.x-=.43*smoothstep(18.5,20.5,age)
		if lookout_age>9.0:
			var steps_to_gate:=smoothstep(9.0,11.8,lookout_age)
			girl.position+=Vector3(-.47,0,.88)*steps_to_gate
			girl.get_node("LegL").rotation.x=.26*sin(steps_to_gate*TAU*2.)
			girl.get_node("LegR").rotation.x=-.26*sin(steps_to_gate*TAU*2.)
		var partner:Vector3=worker.global_position if age>20.4 else wrist.global_position
		partner.z+=.65
		if age<10.9 or (lookout_seen and lookout_age<7.5):partner=coast.skiff.global_position
		if lookout_age>=7.5 and lookout_age<12.1:partner=girl.global_position+Vector3(3.7,0,1.7)
		girl.look_at(Vector3(partner.x,girl.global_position.y,partner.z),Vector3.UP,true)
		# She throws her weight towards the sail, draws back at the teasing,
		# then leans past the smith for a second look before asking for the mallet.
		var over_rail:=smoothstep(7.75,8.68,age)*(1.-smoothstep(10.55,11.65,age))
		var takes_joke:=smoothstep(13.30,14.35,age)*(1.-smoothstep(16.65,17.82,age))
		var leans_in:=smoothstep(19.12,20.28,age)*(1.-smoothstep(22.36,23.60,age))
		var shift:=over_rail*.11-takes_joke*.086+leans_in*.096
		girl.rotate_object_local(Vector3.FORWARD,shift)
		girl.get_node("LegR").rotation.z=shift*.84
		girl.get_node("LegL").rotation.z=shift*.64
		girl.get_node("LegL").rotation.x+=takes_joke*.14
		var fabric_target:=over_rail*.88-takes_joke*.69+leans_in*.65
		cloth_follow=lerpf(cloth_follow,fabric_target,1.-exp(-dt*4.1))
		girl_shawl.set_instance_shader_parameter("shoulder_pull",cloth_follow)
		girl_ribbons.set_instance_shader_parameter("shoulder_pull",cloth_follow*1.34)
		worker.rotation.y=lerp_angle(2.16,PI*.5,entry)
		var wave := smoothstep(7.25,7.85,age)*(1.-smoothstep(11.3,13.0,age))
		var point_reef := smoothstep(7.4,8.2,lookout_age)*(1.-smoothstep(11.4,12.4,lookout_age))
		var holds_breath := smoothstep(23.3,24.6,age)*(1.-smoothstep(0.0,0.7,lookout_age))
		girl.get_node("ArmR").rotation.x=-.19-1.49*wave-.57*holds_breath-1.04*point_reef
		girl.get_node("ArmR").rotation.z=.10+wave*(.26+.39*sin(age*9.1))+.21*point_reef
		coast.skiff.show()
		var first_turn:=smoothstep(7.9,10.8,age)
		var second_turn:=smoothstep(.72,4.65,lookout_age)
		coast.skiff.position=Vector3(16.6,-.7+.085*sin(elapsed*1.7),35.)+Vector3(-2.1,0,-1.3)*first_turn+Vector3(-2.7,0,-2.)*second_turn
		coast.skiff.rotation.y=.23-.62*first_turn-.82*second_turn
		opening_swell.pose(lookout_age)
		var shot:=0 if age<3.6 else (1 if age<4.55 else (7 if age<7.25 else (2 if age<13.0 else (3 if age<18.3 else 4))))
		if age>=7.25 and age<9.05:shot=9
		if shot==4 and age>=22.56 and age<=24.48:shot=8
		if lookout_seen:shot=5 if lookout_age<.62 else (2 if lookout_age<7.5 else (3 if lookout_age<12.1 else 6))
		match shot:
			9:
				at=girl.global_position+Vector3.UP*1.16
				offset=Vector3(2.55,.33,2.70)
			0:
				at=lift.loads[0].global_position.lerp(lift.hand.global_position+Vector3.UP*1.16,.50)
				offset=lift.global_basis*Vector3(1.85,1.13,4.25)
			7:
				var lowered:float=smoothstep(4.9,6.65,age)
				var receiving:=lift.hand.global_position.lerp(lift.receiver.global_position,lowered)+Vector3.UP*1.05
				at=lift.loads[0].global_position.lerp(receiving,.46)
				offset=lift.global_basis*Vector3(2.42,1.15,4.66).lerp(Vector3(-1.08,1.17,4.78),lowered)
			1,5:
				at=freight.global_position+Vector3(-.62,.59,.03);offset=Vector3(-1.79,.72,-2.80)
			2:
				at=reef_marker.global_position.lerp(coast.skiff.global_position,.60)+Vector3.UP*1.15
				var reply_track:=smoothstep(1.8,3.88,lookout_age)
				at=at.lerp(coast.skiff.to_global(Vector3(-.79,1.55,0)),reply_track*.82)
				offset=Vector3(3.3,2.25,-10.8).lerp(Vector3(2.34,1.25,-6.29),reply_track)
				atmosphere.fog_density=lerpf(.017,.013,reply_track)
			3:
				at=girl.global_position.lerp(smith.global_position,.51)+Vector3.UP*1.34
				offset=Vector3(-.12,.28,3.90)
			8:
				var hands:Vector3=smith.get_node("ArmR").global_position.lerp(worker.get_node("ArmR").global_position,.5)
				at=hands+Vector3(0,-.008,.05)
				offset=Vector3(-2.93,.62,-1.68)
			_:
				at=girl.global_position.lerp(worker.global_position,.55)+Vector3.UP*1.15
				offset=Vector3(.22,.72,4.35)
				if shot==6:
					at=smith.global_position.lerp(worker.global_position,.45)+Vector3.UP*1.31;offset=Vector3(-.32,.36,3.95)
		if shot!=cut_index:cam_started=false;cut_index=shot
		cam.fov=36. if shot in [1,3,5,8,9] else 45.

	elif stage in ["call","first_drop","silence","mountain"]:
		var near_bell:=land.frame.global_position+Vector3(-1.45,1.36,-.03)
		var near_winch:=lift.loads[1 if stage in ["silence","mountain"] else 0].global_position
		near_winch=near_winch.lerp(lift.hand.global_position+Vector3.UP*.97,.40)
		var follow:float=smoothstep(.13,1.48,age) if stage in ["first_drop","silence","mountain"] else 0.
		at=near_bell.lerp(near_winch,follow)
		offset=Vector3(-1.8,1.64,5.65).lerp(Vector3(3.5,1.83,7.05),follow)
	elif stage=="invite":
		pilot_berth.pose(15.,elapsed)
		var host:=coast.daughter if learned else land.captain
		at=host.global_position+Vector3.UP*1.12;offset=Vector3(-2.8,1.46,-4.18)
		if not learned:land.captain.global_rotation.y=-2.54;land.captain.get_node("ArmL").rotation.x=-.81+.16*sin(age*2.)
		if learned and song_beat<0 and age>.29:yard_sound(4,coast.daughter.global_position,-1.);song_beat=0
		coast.daughter.rotation.y=-2.58;coast.daughter.get_node("ArmL").rotation.z=-.25;coast.daughter.get_node("ArmR").rotation.z=.19;coast.daughter.get_node("ArmR").rotation.x=-1.12+.17*sin(age*2.)
	elif stage=="punt":
		var axis:=Vector3(cos(yaw),0,sin(yaw))
		at=truck.position+axis*3.6+Vector3.UP*2.1
		offset=-axis*10.+Vector3.UP*3.
	elif stage=="yard":
		at=land.surface(porter).lerp(land.surface(Vector2(1,-3)),.29)+Vector3.UP*1.05;offset=Vector3(0,7.2,11.2)
		if yard_chat_age>=0.:
			var listening_frame:=smoothstep(0.,.95,yard_chat_age)*(1.-smoothstep(11.5,12.5,yard_chat_age))
			var pair:=girl.global_position.lerp(land.apprentice.global_position,.36)+Vector3.UP*1.10
			at=at.lerp(pair,listening_frame)
			offset=offset.lerp(Vector3(-.4,1.0,4.35),listening_frame)
	elif stage=="altar":
		at=worker.global_position.lerp(coast.jar.global_position,.32)+Vector3.UP*.95;offset=Vector3(0,4.4,7.1)
	elif stage=="listen":
		var cup_close:=1.-smoothstep(1.9,3.25,age)
		if answer_time>=0.:cup_close=smoothstep(0.,.64,answer_time)*.44
		at=(land.elder.global_position+Vector3.UP*1.37).lerp(land.cup.global_position,cup_close*.88)
		offset=Vector3(-1.67,.48,-2.67).lerp(Vector3(-.84,.48,-1.24),cup_close)
		if ferry_story and answer_time>=.65 and not lesson_assist:
			var pull:=smoothstep(.65,1.8,answer_time)
			at=at.lerp(land.elder.global_position+Vector3(1.4,1.0,7.5),pull)
			offset=offset.lerp(Vector3(-6.,5.8,-10.),pull)
		if lesson_assist and answer_time>=0.:
			at=land.cup.global_position.lerp(land.elder.global_position+Vector3.UP*1.66,.32)
			at=at.lerp(land.elder.to_global(Vector3(-.83,1.28,.78)),.26)
			offset=Vector3(-.27,.50,-1.66)
	elif stage in ["ring","arrival","ledger"]:
		var u:=smoothstep(1.4,9.,age) if stage=="arrival" else (1. if stage in ["ledger","invite"] else 0.)
		pilot_berth.pose(age if stage=="arrival" else (15. if stage=="ledger" else 0.),elapsed)
		if stage=="arrival":
			if not is_instance_valid(answer_water):
				answer_water=preload("res://port_answer_water.gd").new()
				add_child(answer_water)
			var answering_ship:Node3D=coast.skiff if learned else land.ferry
			answer_water.pose(age,answering_ship,learned)
			if song_beat==1:reply.global_position=answering_ship.global_position+Vector3.UP
		at=land.harbor_frame.global_position+Vector3.UP*2.+Vector3(1.8,0,5.4)*u;offset=Vector3(-7.7,4.5,-8.5)
		var wide:=smoothstep(.78,2.5,age) if stage=="arrival" else (0. if stage=="ring" else 1.)
		at=(land.harbor_frame.global_position+Vector3(-.35,2.15,0)).lerp(at,wide)
		offset=Vector3(-3.05,1.53,4.25).lerp(offset,wide)
		if stage=="arrival" and not learned:
			var wave:=smoothstep(2.3,2.85,age)*(1.-smoothstep(4.5,5.3,age))
			land.captain.get_node("ArmL").rotation.z=-1.98*wave+.26*sin(age*7.)*wave
			if age>=2.26:
				immediate=immediate or age-dt<2.26
				var tie:=smoothstep(6.95,8.45,age)
				var rail:Vector3=land.captain.global_position+Vector3.UP*1.1
				at=rail.lerp(pilot_berth.to_global(pilot_berth.POST),tie*.42)
				offset=land.ferry.global_basis*Vector3(-3.1,2.1,5.9+1.6*tie)
		if stage=="arrival" and learned:
			if age>=4.32:
				immediate=immediate or age-dt<4.32
				at=coast.daughter.global_position+Vector3.UP*1.12
				offset=Vector3(-2.5,.91,1.25).lerp(Vector3(.85,.87,2.85),smoothstep(5.0,7.6,age))
				if age>=8.90:
					immediate=immediate or age-dt<8.90
					at=opening_swell.sailor.global_position+Vector3.UP*1.06
					offset=Vector3(-1.52,.73,-2.74)
			elif age>=2.47:
				immediate=immediate or age-dt<2.47
				at=coast.skiff.global_position+Vector3.UP*.85
				offset=Vector3(-4.3,2.1,-6.5)
		freight.body.rotation.z=.14*sin(age*7.)*exp(-age*.49) if stage=="arrival" else 0.
	elif stage=="crane" and is_instance_valid(rig) and rig.phase=="mount":
		at=land.harbor_frame.global_position+Vector3(-.55,1.92,-.30)
		offset=Vector3(-3.05,1.53,4.25)
	elif stage=="crane":
		# As the trolley reaches the pad, bring the landing into the foreground.
		# The camera tracks the carriage, never the swinging bell.
		var travel:=smoothstep(.12,.89,rig.trolley/rig.length)
		var midpoint:Vector3=rig.start.lerp(rig.pad,.54)
		at=midpoint.lerp(rig.pad,travel*.64)+Vector3.UP*lerpf(1.66,2.02,travel)
		offset=Vector3(-7.7,6.8,7.4).lerp(Vector3(-6.5,5.15,3.8),travel)
		if rig.phase=="recover":
			var watch:=smoothstep(.0,.25,rig.recovery_time)*(1.-smoothstep(1.20,2.48,rig.recovery_time))
			at=at.lerp(rig.recovery_from+Vector3.UP*1.60,watch*.95)
			offset=offset.lerp(Vector3(-4.6,2.70,3.55),watch*.96)
		if rig.phase=="landed" and rig.gentle:
			var seat:=smoothstep(.02,.54,rig.contact_time)
			at=at.lerp(rig.pad+Vector3(-.36,1.10,-.22),seat*.79)
			offset=offset.lerp(Vector3(-4.35,2.4,3.2),seat*.86)
	elif stage in ["dock","berthing"]:
		at=truck.global_position.lerp(land.harbor_frame.global_position,.43)+Vector3.UP*1.45
		offset=Vector3(-9.7,5.55,10.5)
		if stage=="dock" and port_crane.receiver.greeting_this_stop:
			var attention:=smoothstep(2.6,4.4,age)
			var pairing:Vector3=(port_crane.receiver.actor.global_position+Vector3.UP*1.20).lerp(port_crane.lifting_hook.global_position,.32)
			at=at.lerp(pairing,.71*attention)
			var gap:=truck.global_position.distance_to(port_crane.start)
			offset*=lerpf(1.,lerpf(.57,.89,smoothstep(3.,11.,gap)),attention)
	else:
		var ahead := Vector3(cos(yaw), 0, sin(yaw))
		var cruise := smoothstep(1.7, 6.4, absf(speed))
		at = truck.global_position + Vector3.UP * (2.17 + .43 * cruise) + ahead * (1.9 + .85 * cruise)
		offset = -ahead * (11.7 + .88 * cruise) + Vector3.UP * (5.2 - .82 * cruise)
	if stage=="drive" and ferry_story and not layby.outside:
		var forward:=Vector3(cos(yaw),0,sin(yaw))
		at=truck.position+Vector3.UP*4.75+forward*3.4
		offset=-forward*16.2+Vector3.UP*2.85
	if layby.outside:
		var driver:=worker.global_position+Vector3.UP*1.12
		at=tool_roll.frame_subject(driver)
		offset=layby.camera_offset(self,at,tool_roll.frame_scale(driver))
	if stage!="opening":cam.fov=54.+(tailwind*3.5 if stage=="drive" and not layby.outside else 0.)
	if stage!="opening":girl.visible=stage in ["opening","call","first_drop","yard","silence"]
	var returning:=stage in ["arrival","ledger","invite"]
	convoy.show_return(age-5.2 if stage=="arrival" else (11. if returning else -1.))
	convoy.sign.visible=stage!="invite"
	if stage=="first_drop" and age>.55 and age<1.85:
		coast.skiff.show();coast.skiff.rotation.y=-.12-.94*smoothstep(.55,1.7,age);at=coast.skiff.global_position+Vector3.UP*1.1;offset=Vector3(-3.4,1.63,-6.5)
	var convoy_at:=12.9 if learned else 9.8
	if stage=="arrival" and age>convoy_at:
		immediate=immediate or age-dt<=convoy_at
		at=convoy.global_position+Vector3(1.,1.2,-1.8);offset=Vector3(-6.8,4.8,-10.)
	var smoothing:=1. if immediate else 1.-exp(-dt*(6. if stage=="drive" else 3.5))
	if not cam_started or cam.global_position.distance_to(at)>100.:smoothing=1.
	cam.global_position=cam.global_position.lerp(at+offset,smoothing);focus_smooth=focus_smooth.lerp(at,smoothing)
	if ferry_story and stage in ["drive","punt"] and not layby.outside:
		cam.global_position=crossing.clear_eye(land,truck.position+Vector3.UP*1.9,cam.global_position)
	cam.look_at(focus_smooth+Vector3.UP*(sin(elapsed*43.)*shake*.12));cam_started=true
	if stage=="listen":
		var parked_body:=AABB(Vector3(-3.3,.1,-1.32),Vector3(6.45,3.55,2.64))
		var from_view:=truck.to_local(cam.global_position)
		var to_cup:=truck.to_local(land.cup.global_position)
		truck.visible=not parked_body.has_point(from_view) and parked_body.intersects_segment(from_view,to_cup)==null
	else:truck.show()
	work_camera.focus(cam,focus_smooth,1. if (stage=="opening" and cut_index in [1,3,4,5,8]) or (stage=="crane" and is_instance_valid(rig) and rig.phase in ["landed","recover"]) else 0.)
	cast_tick(dt)
	if stage in ["opening","first_drop","mountain"]:lift.hold_brake()
	if stage=="opening":
		var smith_arm:=land.apprentice.get_node("ArmR") as Node3D
		var arm:=worker.get_node("ArmR") as Node3D if age>=MALLET_HANDOFF else smith_arm
		var beat:=lookout_age if age>=MALLET_HANDOFF else age-4.05
		var ready:=smoothstep(MALLET_HANDOFF,25.,age) if age>=MALLET_HANDOFF else smoothstep(3.0,3.69,age)
		if age>=MALLET_HANDOFF and not lookout_seen:beat=-1.
		var recoil:=smoothstep(.03,.22,beat)
		var settle:=smoothstep(.26,.66,beat)
		arm.rotation.x=-.32-.62*ready+.43*smoothstep(-.11,0.,beat)-.48*recoil+.61*settle
		arm.rotation.z=.09
		var tool:Vector3=Vector3(-.10,-.36,.32).normalized()
		tool=tool.lerp(Vector3(.05,.62,.52).normalized(),ready)
		var strike:=smoothstep(-.11,.0,beat)*(1.-recoil)
		var target:Vector3=freight.global_position+Vector3(-.65,.42,-.07)
		var forward:Vector3=arm.get_parent().global_basis*tool
		forward=forward.lerp((target-mallet.global_position).normalized(),strike).normalized()
		forward=forward.lerp(arm.get_parent().global_basis*Vector3(.10,-.50,.47).normalized(),settle).normalized()
		var show_grip:=smoothstep(22.48,23.17,age)*(1.-smoothstep(24.02,24.66,age))
		forward=forward.slerp(Vector3(-.61,.45,-.65).normalized(),show_grip)
		mallet.look_at(mallet.global_position+forward,Vector3.UP,true)
	else:mallet.rotation=Vector3.ZERO
	mallet_grip.update()
	var awaken:=0.
	lift.casting_echo((lookout_age if lookout_seen else age-4.05) if stage=="opening" else -1.)
	if stage=="opening":
		var since_blow:float=lookout_age if lookout_seen else age-4.05
		var ring_motion:=sin(13.*since_blow)*exp(-3.8*since_blow) if since_blow>=0. else 0.
		freight.body.rotation.z=.069*ring_motion
		freight.body.position=Vector3.UP*1.30-freight.body.basis*(Vector3.UP*1.30)
		awaken=1.-smoothstep(.0,1.45,absf(since_blow))
	elif stage=="first_drop" or stage=="arrival":awaken=1.-smoothstep(1.3,3.2,age)
	elif stage=="drive" and echo_age<2.5:awaken=sin(PI*clampf(echo_age/2.5,0.,1.))
	elif stage in ["inlay","mountain"]:awaken=.82
	freight.answer(awaken,dt)
	if freight.tongue:freight.tongue.rotation.x=swing*.55+sin(echo_age*12.)*exp(-echo_age*2.2)*.35
	if stage in ["ring","arrival","ledger","invite"]:
		var stroke:=0.
		if stage=="arrival":
			stroke=signal_pulse(age,.38,1.04) if learned else 1.-smoothstep(.08,.52,age)
		freight.body.position=Vector3.UP*1.30-freight.body.basis*(Vector3.UP*1.30)
		freight.tongue.rotation=Vector3(.49*stroke,0,-.57*stroke)
		port_tackle.mounted(freight,worker,stroke)
	var warning:=rope_grip.available(slip/BELL_RAIL,speed,catch_left,brace_left)
	cue_strap.visible=stage=="drive" and not return_trip and not layby.outside and (warning or brace_left>0.)
	if cue_strap.visible:cue_strap.scale=Vector3.ONE*(1.+.065*sin(PI*catch_left/Catch.WINDOW))
	var strap_hint:=rope_grip.hint(slip/BELL_RAIL,speed,catch_left,brace_left)
	if stage=="drive" and not return_trip and not layby.outside and not pause_panel and (not strap_hint.is_empty() or tag_time>0. or hit_lock>0. or absf(slip)>.37):
		bell_tag.set_balance(true,slip/BELL_RAIL)
		var detail:=strap_hint
		if tag_time>0. and (hit_lock>0. or detail.is_empty()):detail=tag_text
		elif hit_lock>0. and detail.is_empty():detail="货物受冲击"
		var bell_center:=cam.unproject_position(freight.global_position+Vector3.UP*.85)
		var right:=cam.global_basis.x
		var radius:=cam.unproject_position(freight.global_position+right*1.62+Vector3.UP*.85).distance_to(bell_center)
		var reserve:=Rect2(bell_center-Vector2(radius,radius*1.26),Vector2(radius*2.,radius*2.52))
		bell_tag.follow(cam,freight.global_position+Vector3.UP*1.48,"回声钟",hp,detail,warning or hit_lock>0.,reserve)
	else:bell_tag.hide()
func next_task()->String:
	if layby.outside:return "回到车门边可以上车。"
	if return_trip:return "沿山路随意走走，或回白帆港接夜船。"
	match stage:
		"opening":return "去铸钟山借一口钟，给雾里的渡船引路。"
		"call","first_drop":return "敲一次钟，看对坡的学徒怎么放篮。"
		"yard":
			if not carried:return "到木架旁，把回声钟抬起来。"
			return "沿木坡走上车尾，放好铜钟。" if gate_passed else "转动钟杠，从两根石柱之间穿过去。"
		"silence","drive":
			if ferry_story and not learned:return "进旧渡湾，向老船主学叫红帆回家的船号。"
			if ferry_story and old_road and pos.x>=land.FAR_QUAY-3.:return "顺着灯房后的海岬路进港，把船号敲给红帆听。"
			return "翻过石耳山口，把船号敲给港外的红帆听。" if learned else "把铜钟送到白帆港。两条路都能到。"
		"camp_talk":return "听听帆匠的托付，再带上钟垫出发。"
		"listen":return "跟老渡工学敲家里的船号。"
		"altar","inlay","mountain":return "把陶片装回石台，给山上的人传个信。"
		"dock","crane":return "把铜钟吊到码头的圆垫上。"
		"ring":return "敲响港钟，让雾里的船听见。"
		"arrival","ledger":return "等渡船靠岸，再收下运费。"
		"invite":return "随船开夜班，或回委托簿接下一单。"
	return "把回声钟送到白帆港。"

func update_hud()->void:
	if not is_instance_valid(title):return
	
	var names:=["铸钟山","石耳峡","双路岭","云背垭口","白帆港"]
	title.text="第一声港钟　/　"+str(names[land.region(pos.x)])
	caption.text="把回声钟送到白帆港"
	ledger.text=phrase if phrase_left>0. else ""
	match stage:
		"opening":
			controls.text="";ledger.text=""
			if age<3.6:ledger.text="山脚工人：绳紧了，师傅！您敲吧，我手都酸了。"
			elif age>=7.25 and age<10.8:ledger.text="女孩：爸！这儿！……哎，那面红帆。又开过头了！"
			elif age>=13. and age<18.3:ledger.text="师傅：丫头，你就是把袖子甩出去，你爸隔着雾也看不见哪。"
			elif age>=19.2 and age<23.5:ledger.text="女孩：我喊半天他不理。倒是您刚才一敲，他就回头了。"
			elif age>=23.5:ledger.text="女孩：你也敲一下呗？我看着呢。他要是听见，会举灯的。"
			if age>=INVITATION_AT:controls.text="空格　试着敲一声"
			if lookout_seen:
				controls.text="";ledger.text=""
				if lookout_age>=4.8 and lookout_age<7.5:ledger.text="女孩：灯！看吧，我就知道。"
				elif lookout_age>=7.5 and lookout_age<12.1:ledger.text="女孩：哎，爸，别再往这边了！……师傅，那底下全是礁。"
				elif lookout_age>=12.1:ledger.text="师傅：这钟得换个地方响。劳驾，帮我送到白帆港？好让她爸找着岸。"
				if lookout_age>=ACCEPT_AT:controls.text="E　我来运钟"

		"call":title.text="铸钟山";caption.text="女孩盯着红帆";ledger.text="女孩：你敲，我看着。";controls.text="E  拿起钟杠"

		"first_drop":title.text="铸钟山　/　早班";controls.text="";ledger.text="女孩：船头转过来了。把钟带到港口试试。" 
		"silence":title.text="铸钟山　/　第二篮";caption.text="铜钟已经上车";controls.text="E  发车去白帆港" if age>=1.35 else "";ledger.text="师傅：嗐，我还敲它干什么。钟都在你车上了。第二篮啊，先让它吊着吧。"
		"invite":
			title.text="白帆港　/　入夜";caption.text="蓝棚木阶的夜渡正要启航"
			ledger.text="渡工女儿：爷爷还在山上等消息。能把信带给双灯窑的窑工吗？他明早上山。" if learned else "领港人：我得去蓝棚木阶接晚班。你也来？船上那块干净板子给你坐。"
			if learned and letter_history==1:ledger.text="渡工女儿：信还在船上。去双灯窑那班船，你一起来吗？"
			if learned and letter_history==2:ledger.text="渡工女儿：爷爷收到了，谢谢你。今晚还跟我们跑一班吗？"
			controls.text="E  跟船去双灯窑　　 B  回委托簿" if learned and letter_history<2 else "E  随船开夜班　　 B  回委托簿"
		"yard":
			controls.text="WASD  走动" if not carried and yard_chat_age<0. else ""
		"drive":
			caption.text=("%d km/h　·　借风" if tailwind>.65 else "%d km/h")%roundi(absf(speed)*3.6)
			controls.text="W 加速　 A D 转向　 S 刹车" if pos.x<48. else ""
			if ferry_story and learned and not return_trip and near(land.road(land.WATCH,true,8.6),18.) and absf(speed)<3.:controls.text="E  搭渡台去对岸借引雾灯" if not crossing.lamp_claimed else "E  驾车登渡台"
			if controls.text=="" and ((pos.x>land.FORK-80. and pos.x<land.FORK+105.) or (mist_wait>4.5 and pos.x>1224. and fog_reach<pos.x+15.)):controls.text="空格  敲钟问路"
			if near(land.road(END),50.):
				controls.text=""
				if phrase_priority==0:ledger.text=""
		"camp_talk":
			title.text="旧渡路　/　帆匠的红棚";caption.text="帆匠把一层厚布垫在钟下"
			ledger.text="帆匠：先让我把布垫上。这么颠，我坐你车上都嫌硌，何况这么大口钟。"
			if age>=4.6:ledger.text="帆匠：还有这个，山口那只陶耳上掉的。我揣了一路。你经过那儿，替我安回去成吗？"
			controls.text="E  收好钟垫和陶片，继续赶路"
		"altar":title.text="云背垭口　/　给山留声";controls.text="WASD  走动"
		"inlay":title.text="云背垭口";caption.text="把陶片还给山";ledger.text="陶片严丝合缝。远远地，又响起了师傅敲木架的声音。";controls.text=""
		"mountain":title.text="此刻　/　铸钟山";caption.text="学徒又敲了一下空钟架";controls.text="";ledger.text="学徒：师傅，我听见啦！这就放第二篮。"
		"punt":
			title.text="旧渡湾　/　缆渡";caption.text="桥那头的低岸可以下车";controls.text="W / S  绞缆进退　 A / D  调整船位";ledger.text=""
			if not crossing.lamp_claimed:
				caption.text="对岸灯房 · 檐下挂着一盏引雾灯"
				if crossing.alongside():controls.text="E  接过引雾灯　　 松开再按 W  离泊"
			else:ledger.text=phrase if phrase_left>0. else ""
		"listen":
			title.text="旧渡路　/　那只搪瓷杯";caption.text="旧渡工用过的家船号"
			controls.text="看杯口亮起的节奏";ledger.text=phrase if phrase_left>0. else "老渡工：先别倒水。你听听我这只豁口杯。"
			if age>3.3 and answer_time<0.:
				controls.text="空格  敲杯　　R  再听一遍　　E  请爷爷带着敲"
				ledger.text=["老渡工：红帆上那个，以前赖床我就这么叫他。你也敲敲？","老渡工：嗯，还有一下轻的。他这会儿还装睡呢。","老渡工：末了这声留长点儿。听见这个，他就知道粥要凉了。"][clampi(lesson_hits,0,2)] if phrase_left<=0. else phrase
			elif answer_time>=0.:
				controls.text="";ledger.text=phrase
		"berthing":
			caption.text="靠上吊车";controls.text=""
		"dock":
			caption.text="把回声钟安在港口钟架上"
			controls.text=""
		"crane":
			controls.text=rig.hint
			if rig.phase=="carry":controls.text="A / D  移动吊车　　"+rig.hint
			elif rig.phase=="landed" and not rig.gentle:controls.text="车板冲击" if rig.over_truck_bed(freight.global_position) else "落偏了"
			if rig.phase=="landed" and not rig.gentle:controls.text+="　铜钟完整度 −%.1f"%port_impact_loss()
		"ring":controls.text="敲出爷爷教你的船号" if learned else ""
		"arrival":controls.text=""
		"ledger":
			title.text="白帆港　/　第一笔入账";caption.text="港钟已挂好，下一班夜渡会听见它。"
			ledger.text="旧渡工的家船与领港船都已回港" if learned else "领港船已靠岸　·　旧渡路上，还有一种钟声"
			if blessing:ledger.text+="　·　铸钟山重获回声"
			controls.text="E　去木阶看看" if previously_paid else ("运费 %d 枚　·　E 收下运费，去木阶"%fare(hp,learned,rigging_repaired) + ("" if fitted else "　　Q 留 12 枚缝永久钟毡，再去木阶"))
	if pause_panel:
		title.text="已暂停　/　行程已记下";caption.text="进度已保存";controls.text="E / Esc  继续　　B  回委托簿";ledger.text="路上用 W 加速、S 刹车，A D 转向。空格敲钟，货物快撞栏时点左键。"
		if return_trip:ledger.text="J 选沿途去处，T 看方向。路上可以随时掉头。"
		if layby.outside:ledger.text="WASD 散步。走回车门，按 E 上车。"
	manifest.visible=not waybill.visible
	var show_text:=(stage!="ledger" or pause_panel) and not waybill.visible
	for text_node in [title,caption,controls,ledger]:text_node.visible=show_text
	var mounting:bool=stage=="crane" and is_instance_valid(rig) and rig.phase=="mount"
	if stage=="crane" and is_instance_valid(rig) and rig.phase=="recover" and not pause_panel:controls.text="收钩回车"
	if mounting and not pause_panel:controls.text=""
	var cinematic:=(mounting or stage in ["opening","first_drop","silence","mountain","arrival","invite","inlay"]) and not pause_panel and not waybill.visible
	cinema_bars.visible=cinematic
	controls.position.y=610. if cinematic else 637.
	ledger.position.y=550. if cinematic else 571.
	if cinematic or (yard_chat_age>=0. and not pause_panel and not waybill.visible):
		title.hide();caption.hide();manifest.hide();guide.hide();bell_tag.hide()
		ledger.add_theme_constant_override("outline_size",5)
	else:
		guide.visible=not waybill.visible
	if stage in ["listen","dock","berthing"] and not pause_panel and not waybill.visible:
		title.hide();caption.hide();controls.hide()
	if mounting and not rig.gentle and not pause_panel and not waybill.visible and port_tackle.elapsed<1.8:
		manifest.show()
	if stage=="ring" and not pause_panel and not waybill.visible:
		title.hide();caption.hide();controls.hide();ledger.hide();manifest.hide()
	if stage=="crane" and not pause_panel and not waybill.visible:
		title.hide();caption.hide();controls.hide()
		ledger.visible=rig.phase in ["landed","recover","mount"] and phrase_left>0. and phrase.begins_with("铜匠：")
	manifest.refresh()
	if not pause_panel and not waybill.visible:
		if return_trip and stage=="drive":
			title.hide();caption.hide();bell_tag.hide();guide.hide();manifest.show()
			controls.text="";controls.hide()
		if stage=="invite":controls.text+="　 Q 开空车回山";controls.show()
		if at_canal_exit():controls.text="E　驶入渠首沿岸路";controls.show()
		if at_mill_turnoff():controls.text="E　停靠西风磨坊";controls.show()
	if layby.outside and not pause_panel and not waybill.visible:
		for item in [title,caption,ledger,bell_tag,manifest,guide]:item.hide()
		controls.text="E　上车" if porter.distance_to(layby.door(self))<2.25 else ""
		var tool_action:=tool_roll.prompt(self)
		if not tool_action.is_empty():controls.text=tool_action
		if phrase_left>0. and (phrase.begins_with("磨坊跑腿：") or phrase.begins_with("铜轴")):ledger.text=phrase;ledger.show()
		controls.visible=not controls.text.is_empty()
	elif layby.can_park(self) and not pause_panel and not waybill.visible:
		controls.text="E　停车下车";controls.show()
	sync_spoken_caption()
func sync_spoken_caption()->void:
	var caption_line:=ledger.text
	if caption_line==performed_caption:return
	performed_caption=caption_line
	var split:=caption_line.find("：")
	var speaker:=caption_line.left(split) if split>0 else ""
	var words:=caption_line.substr(split+1) if split>0 else ""
	yard_daughter_face.articulation.read(words if speaker=="女孩" else "")
	foreman_face.articulation.read(words if speaker=="师傅" else "")
	apprentice_face.articulation.read(words if speaker in ["山脚工人","学徒"] else "")
	ferryman_face.articulation.read(words if speaker=="老渡工" else "")
	sailmaker_face.articulation.read(words if speaker=="帆匠" else "")
	daughter_face.articulation.read(words if speaker=="渡工女儿" else "")
	pilot_face.articulation.read(words if speaker=="领港人" else "")
	coast.red_sail_skipper.pose.articulation.read(words if speaker=="渡工" else "")

static func fare(integrity:float,song:bool,repaired:=false)->int:return 14+(12 if integrity>=90 else (7 if integrity>=60 else 2))+(6 if song else 0)-(4 if repaired else 0)

