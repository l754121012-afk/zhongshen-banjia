extends Node3D
const Land:=preload("res://ringbay/island_land.gd")
var land:=Land.new()
var daylight:DirectionalLight3D
var air:Environment
var sky_finish:ShaderMaterial
var ambience:Array[AudioStreamPlayer]=[]
var last_weather_pos:=Vector2(INF,INF)
var chassis:=preload("res://road_chassis.gd").new()
var wheel_soil:=preload("res://lorry_wheel_soil.gd").new()
var truck:Node3D
var cargo:Node3D
var engine:=AudioStreamPlayer3D.new()
var wheels:Array[Node3D]=[]
var bell_contact:=MeshInstance3D.new()
var cam:=Camera3D.new()
var chart:=preload("res://ringbay/chart.gd").new()
var pos:=Vector2(-128,-82)
var yaw:=.65
var speed:=0.
var overview:=false
var ready_map:=false
var orbit:=false
var az:=0.
var tilt:=0.
var released_at:=Vector2.ZERO
var loaded:=false
var delivered:=false
var blessed:=false
var sail:=-1.
var waiting_boat:=Vector2.ZERO
var crossing_from:=Vector2.ZERO
var crossing_to:=Vector2.ZERO
var boarding:=Vector2.ZERO
var recall:=0.
var sail_start:=Vector2.ZERO
var sail_end:=Vector2.ZERO
var timer:=0.
var message:=""
const LOCAL:={"quarry":["forge","铸钟铜料"],"terraces":["market","榨油坊的橄榄"],"mesa":["lamp","山庙的灯油"],"saltern":["port","盐场的粗盐"],"headland":["mill","测风旗"]}
const NAMES:={"forge":"铸钟山","market":"南湾集市","lamp":"对岸灯房","port":"白帆港","mill":"磨坊桥"}
var consignment:=""
var stamps:Dictionary={}
var parcel:Node3D
var t:=0.
var cargo_yard:Transform3D
var yard_parent:Node3D
var bypass_save:=false
const SAVE:="user://island.cfg"

func _ready()->void:
	light_world()
	add_child(land);land.build()
	pos=land.nodes.forge
	truck=land.art.truck(self)
	var footprint:=PlaneMesh.new();footprint.size=Vector2(2.04,2.04)
	var contact_mat:=ShaderMaterial.new();contact_mat.shader=preload("res://ringbay/cargo_contact.gdshader")
	bell_contact.mesh=footprint;bell_contact.material_override=contact_mat;truck.add_child(bell_contact)
	bell_contact.position=Vector3(-1.42,1.28,0);bell_contact.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;bell_contact.hide()
	add_child(wheel_soil);wheel_soil.build(land.art)
	for w in truck.find_children("*","Node3D",true,false):
		if w.name.begins_with("wheel_"):wheels.append(w)
	cargo=land.bell;cargo_yard=cargo.transform;yard_parent=cargo.get_parent()
	var sound:=preload("res://audio/passing_freight.wav").duplicate() as AudioStreamWAV
	sound.loop_mode=AudioStreamWAV.LOOP_FORWARD;sound.loop_end=roundi(sound.get_length()*sound.mix_rate)
	engine.stream=sound;truck.add_child(engine);engine.max_distance=60.;engine.volume_db=-25.;engine.play()
	add_child(cam);cam.current=true;cam.far=3000.
	var canvas:=CanvasLayer.new();add_child(canvas);canvas.add_child(chart);chart.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);chart.mouse_filter=Control.MOUSE_FILTER_IGNORE;chart.game=self
	bypass_save=OS.get_environment("RINGBAY_QA")=="1"
	if not bypass_save:restore()
	waiting_boat=berth(land.nodes.quay,land.nodes.lamp);land.boat.position=Vector3(waiting_boat.x,.08,waiting_boat.y)
	place_truck();camera_follow(1.);ready_map=true
	get_viewport().size_changed.connect(func():if overview:set_plan())
func light_world()->void:
	var sun:=DirectionalLight3D.new();add_child(sun);sun.rotation_degrees=Vector3(-46,-46,0);sun.light_color=Color("#ffe6bf");sun.light_energy=.91;sun.shadow_enabled=true;sun.directional_shadow_max_distance=500.;sun.shadow_bias=.045
	var e:=Environment.new();e.background_mode=Environment.BG_SKY;var sky:=Sky.new();var sky_mat:=ProceduralSkyMaterial.new()
	sky_mat.sky_top_color=Color("#7da9c1");sky_mat.sky_horizon_color=Color("#e4ddc6");sky.sky_material=sky_mat;e.sky=sky;e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR;e.ambient_light_color=Color("#dfdfde");e.ambient_light_energy=.52;e.tonemap_mode=Environment.TONE_MAPPER_FILMIC;e.tonemap_exposure=.94
	var we:=WorldEnvironment.new();we.environment=e;add_child(we)
	var sky_paint:=ShaderMaterial.new()
	sky_paint.shader=preload("res://ringbay/maritime_sky.gdshader")
	sky_paint.set_shader_parameter("cloud_field",preload("res://ringbay/clouds.png"))
	sky.sky_material=sky_paint
	sun.rotation_degrees=Vector3(-32,-61,0);sun.light_color=Color("#ffead0")
	e.ambient_light_color=Color("#c7dbec");e.ambient_light_energy=.72
	e.fog_enabled=true;e.fog_density=.00048;e.fog_light_color=Color("#a9bfca")
	e.fog_sky_affect=.12
	daylight=sun;air=e;sky_finish=sky_paint
	if DisplayServer.get_name()=="headless":return
	for stream:AudioStreamWAV in [preload("res://ringbay/grove.wav"),preload("res://ringbay/surf.wav"),preload("res://ringbay/ridge.wav")]:
		stream.loop_mode=AudioStreamWAV.LOOP_FORWARD;stream.loop_end=roundi(stream.get_length()*stream.mix_rate)
		var speaker:=AudioStreamPlayer.new();speaker.stream=stream
		speaker.volume_db=-80.;add_child(speaker);speaker.play();ambience.append(speaker)

func district_air()->void:
	if last_weather_pos.distance_squared_to(pos)<.36:return
	last_weather_pos=pos
	var grove:=1.-smoothstep(.62,1.26,((pos-Vector2(-395,-37))/Vector2(96,122)).length())
	var garden:=1.-smoothstep(.48,1.3,((pos-Vector2(-120,28))/Vector2(99,59)).length())
	var ridge:=1.-smoothstep(.6,1.34,((pos-Vector2(200,-204))/Vector2(170,83)).length())
	var coast:=smoothstep(100.,190.,pos.x)*smoothstep(-83.,24.,pos.y)
	var gorge:=1.-smoothstep(.45,1.26,((pos-Vector2(4,-60))/Vector2(55,38)).length())
	var cave:=1.-smoothstep(4.,15.,land.cave_distance(pos))
	var haze:=Color("#afbfc9").lerp(Color("#97ab98"),grove).lerp(Color("#e1b889"),ridge).lerp(Color("#9ababc"),coast)
	air.fog_light_color=haze
	air.fog_density=.00048+.0028*grove+.0013*ridge+.0013*coast+.00074*gorge
	air.ambient_light_color=Color("#c7dbec").lerp(Color("#b4d2be"),grove).lerp(Color("#dce1bb"),garden).lerp(Color("#abc3dd"),gorge)
	air.ambient_light_energy=.72+.10*grove-.16*cave
	daylight.light_color=Color("#ffead0").lerp(Color("#fff3cc"),garden).lerp(Color("#ffd297"),ridge).lerp(Color("#e1f2f6"),coast)
	sky_finish.set_shader_parameter("air_tint",haze)
	sky_finish.set_shader_parameter("air_mix",.15+.48*maxf(grove,maxf(coast,ridge)))
	var gains:=[maxf(grove,.62*garden),coast*(1.-.78*cave),maxf(ridge,.38*gorge)]
	for i in ambience.size():ambience[i].volume_db=linear_to_db(maxf(.0001,float(gains[i])*.23))

func _exit_tree()->void:
	for speaker in ambience:
		speaker.stop();speaker.stream=null
	ambience.clear()
func near(key:String,dist:=8.)->bool:return pos.distance_to(land.nodes[key])<dist
func prompt()->String:
	if timer>0.:return message
	if sail>=0.:return "渡船正在过湾"
	if consignment!="" and near(LOCAL[consignment][0]):return "E  交付"+str(LOCAL[consignment][1])
	if consignment!="" and not near("quay") and not near("lamp"):return str(LOCAL[consignment][1])+"  →  "+str(NAMES[LOCAL[consignment][0]])+"     ·     G  看全岛"
	if not loaded:
		for key:String in LOCAL:
			if near(key):return "E  捎上"+str(LOCAL[key][1])+"  ·  送往"+str(NAMES[LOCAL[key][0]])
	if near("forge") and not loaded and not delivered:return "E  装钟    ·    WASD 行车    ·    G 看全岛"
	if near("port") and loaded:return "E  把钟交给港务所"
	if near("lamp") and not blessed:return "E  向守塔人借灯"
	if near("quay") or near("lamp"):return "E  载车过湾"
	if delivered:return "钟已到港  ·  自由行车      G  看全岛"
	return "送钟到白帆港     ·     G  看全岛" if loaded else "自由行车     ·     G  看全岛"
func say(words:String)->void:message=words;timer=3.5
func _unhandled_input(ev:InputEvent)->void:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		match ev.keycode:
			KEY_G:
				overview=not overview
				if overview:set_plan()
				else:cam.projection=Camera3D.PROJECTION_PERSPECTIVE;camera_follow(1.)
			KEY_E:
				if not overview:action()
	if not overview:
		if ev is InputEventMouseButton and ev.button_index==MOUSE_BUTTON_RIGHT:
			orbit=ev.pressed
			released_at=pos
		if ev is InputEventMouseMotion and orbit:
			az-=ev.relative.x*.008;tilt=clampf(tilt+ev.relative.y*.035,-2.5,6.)
func set_plan()->void:
	last_weather_pos=Vector2(INF,INF);air.fog_density=.00035
	daylight.light_color=Color("#ffead0");air.ambient_light_color=Color("#c7dbec")
	air.ambient_light_energy=.72;air.fog_light_color=Color("#b4c7cd")
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	var pivot:=Vector3(-8,16,-4)
	var dir:=Vector3(-.54,1.40,.78).normalized()
	cam.position=pivot+dir*1200.;cam.look_at(pivot);cam.keep_aspect=Camera3D.KEEP_HEIGHT
	var lo:=Vector2(INF,INF);var hi:=-lo
	for p:Vector2 in land.shore:
		var q:=cam.to_local(land.point(p));var xy:=Vector2(q.x,q.y)
		lo=lo.min(xy);hi=hi.max(xy)
	for p:Vector3 in land.pins.values():
		var q:=cam.to_local(p+Vector3.UP*6.);var xy:=Vector2(q.x,q.y)
		lo=lo.min(xy);hi=hi.max(xy)
	var mid:=(hi+lo)*.5
	cam.position+=cam.global_transform.basis.x*mid.x+cam.global_transform.basis.y*mid.y
	var ratio:=get_viewport().get_visible_rect().size.aspect()
	cam.size=maxf((hi.y-lo.y)*1.16,(hi.x-lo.x)*1.13/ratio);chart.queue_redraw()
func camera_follow(dt:float)->void:
	district_air()
	if not orbit and pos.distance_to(released_at)>6.:
		az=lerp_angle(az,0.,1.-exp(-dt*1.6));tilt=lerpf(tilt,0.,1.-exp(-dt*1.6))
	var axis:=Vector2.from_angle(yaw+az)
	var at:=truck.position+Vector3.UP*2.1
	var want:=at+Vector3(-axis.x*12.,5.8+tilt,-axis.y*12.)
	var tunnel:=1.-smoothstep(4.,15.,land.cave_distance(pos))
	want=want.lerp(at+Vector3(-axis.x*4.,2.2,-axis.y*4.),tunnel)
	for i in range(1,11):
		var f:=i*.1;var v:=at.lerp(want,f)
		want.y=maxf(want.y,at.y+(land.height(Vector2(v.x,v.z))+1.1-at.y)/f)
	cam.position=want if dt>=.9 else cam.position.lerp(want,1.-exp(-dt*7.))
	cam.look_at(at+Vector3(axis.x*2.,0,axis.y*2.))
func attach_bell()->void:
	cargo.reparent(truck,false);cargo.transform=Transform3D(Basis.IDENTITY,Vector3(-1.42,1.27,0));loaded=true
	land.bell.set("carrier",truck);land.bell.call("update_lashings")
	bell_contact.show()
func unload()->void:
	cargo.reparent(land,false);cargo.transform=Transform3D(Basis.IDENTITY,land.point(land.nodes.port+Vector2(4,2))+Vector3.UP*.1);loaded=false;delivered=true
	land.bell.set("carrier",null);land.bell.call("update_lashings")
	bell_contact.hide()
func action()->void:
	if absf(speed)>2. or sail>=0.:return
	if consignment!="" and near(LOCAL[consignment][0]):
		say(str(LOCAL[consignment][1])+"已签收。");stamps[consignment]=true;consignment="";parcel.queue_free();store_progress();return
	if not loaded and consignment=="":
		for key:String in LOCAL:
			if near(key):load_parcel(key);say("已经装车，送往"+str(NAMES[LOCAL[key][0]])+"。");store_progress();return
	if near("forge") and not loaded and not delivered and consignment=="":attach_bell();say("绳子收好了。港口等着这口钟。")
	elif near("port") and loaded:unload();say("港务所已签收。")
	elif near("lamp") and not blessed:
		blessed=true;mount_light();say("守塔人把引雾灯挂在了车头。")
	elif near("quay") or near("lamp"):
		sail_start=land.nodes.quay if near("quay") else land.nodes.lamp
		sail_end=land.nodes.lamp if near("quay") else land.nodes.quay
		boarding=pos;crossing_from=berth(sail_start,sail_end);crossing_to=berth(sail_end,sail_start)
		recall=clampf(waiting_boat.distance_to(crossing_from)/12.,0.,9.)
		sail=0.;speed=0.;chassis.reset()
		wheel_soil.hide()
	store_progress()
func berth(a:Vector2,b:Vector2)->Vector2:
	for i in range(1,51):
		var p:=a.lerp(b,i*.01)
		if land.height(p)<-.1:return p
	return a.lerp(b,.32)
func load_parcel(key:String)->void:
	consignment=key;parcel=land.art.crate(truck,Vector3(-1.2,1.33,0),1.1)
func mount_light()->void:
	land.art.ball(truck,Vector3(1.35,1.55,.71),Vector3(.34,.48,.34),"#ffcf68")
	var l:=OmniLight3D.new();truck.add_child(l);l.position=Vector3(1.35,1.55,.71);l.light_color=Color("#ffca73");l.omni_range=7.;l.light_energy=2.
func store_progress()->void:
	if bypass_save:return
	var f:=ConfigFile.new()
	f.set_value("bay","pos",sail_start if sail>=0. else pos);f.set_value("bay","yaw",yaw);f.set_value("bay","loaded",loaded);f.set_value("bay","delivered",delivered);f.set_value("bay","blessed",blessed);f.set_value("bay","local",consignment);f.set_value("bay","stamps",stamps);f.save(SAVE)
func restore()->void:
	var f:=ConfigFile.new()
	if f.load(SAVE)!=OK:return
	pos=f.get_value("bay","pos",pos);yaw=f.get_value("bay","yaw",yaw)
	if f.get_value("bay","delivered",false):unload()
	elif f.get_value("bay","loaded",false):attach_bell()
	var local:=str(f.get_value("bay","local",""));stamps=f.get_value("bay","stamps",{})
	if LOCAL.has(local) and not loaded:load_parcel(local)
	if f.get_value("bay","blessed",false):blessed=true;mount_light()
func _notification(what:int)->void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST and ready_map:store_progress()
func place_truck()->void:
	truck.position=land.point(pos);truck.rotation.y=-yaw
func move_vehicle(dt:float,gas:float,steer:float)->void:
	var axis:=Vector2.from_angle(yaw);var grade:=land.height(pos+axis*.5)-land.height(pos-axis*.5)
	var loose:=smoothstep(3.3,7.,land.distance_to_road(pos,true))
	var rolling_penalty:=loose*.5
	speed=chassis.accelerate(dt,speed,gas,lerpf(13.3,5.5,rolling_penalty),3.4,grade,rolling_penalty)
	yaw+=chassis.steer(dt,steer,speed)*dt;axis=Vector2.from_angle(yaw)
	var next:=pos+chassis.roll(dt,axis,speed,loose,false)*dt
	if land.clear(next) and absf(land.height(next)-land.height(pos))<maxf(.11,next.distance_to(pos)*.88):pos=next
	else:speed=0.;chassis.reset()
	place_truck();truck.rotation.z=lerp_angle(truck.rotation.z,atan(grade)+chassis.pitch,1.-exp(-dt*6.))
	for w in wheels:w.rotation.z-=speed*dt/.52
	engine.pitch_scale=.71+.56*absf(speed)/13.3;engine.volume_db=-25.+absf(speed)*.35
	var stone_port:=smoothstep(90.,145.,pos.x)*smoothstep(-45.,0.,pos.y)
	var dust:=smoothstep(2.,8.,absf(speed))*(.45+.55*loose)*(1.-stone_port)
	wheel_soil.emit_trail(truck,absf(speed),dt,dust,1.,land.point)
func _physics_process(dt:float)->void:
	if not ready_map:return
	chart.queue_redraw()
	if overview:return
	t+=dt;timer=maxf(0.,timer-dt);land.rotor.rotation.z+=dt*.46
	if sail>=0.:
		sail+=dt
		var elapsed:=sail-recall
		var boat_at:=crossing_from
		if elapsed<0.:boat_at=waiting_boat.lerp(crossing_from,smoothstep(0.,recall,sail))
		elif elapsed<1.5:
			var u:=smoothstep(0.,1.5,elapsed)
			pos=boarding.lerp(crossing_from,u);truck.position=land.point(boarding).lerp(Vector3(crossing_from.x,.28,crossing_from.y),u)
		elif elapsed<9.5:
			boat_at=crossing_from.lerp(crossing_to,smoothstep(1.5,9.5,elapsed));pos=boat_at;truck.position=Vector3(pos.x,.28,pos.y)
		else:
			boat_at=crossing_to;var u:=smoothstep(9.5,11.2,elapsed);pos=crossing_to.lerp(sail_end,u)
			truck.position=Vector3(crossing_to.x,.28,crossing_to.y).lerp(land.point(sail_end),u)
		land.boat.position=Vector3(boat_at.x,.08,boat_at.y);land.boat.rotation.y=-(sail_end-sail_start).angle()
		if elapsed>=0.:truck.rotation=Vector3(0,land.boat.rotation.y,0)
		if elapsed>=11.2:sail=-1.;waiting_boat=crossing_to;yaw=(sail_start-sail_end).angle();place_truck();released_at=pos;store_progress()
	else:
		var gas:=float(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))-float(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
		var turn:=float(Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT))-float(Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT))
		move_vehicle(dt,gas,turn)
	camera_follow(dt)
