extends Node3D

const HEAD:=preload("res://vineyard_land.gd").CANAL_PARK
const HEAD_WORK_RADIUS:=4.5
const WHEEL_BASE:=HEAD+Vector2(0,6.5)
const GARDEN:=Vector2(36,7)
var a:=preload("res://workshop.gd").new()
var craft:=preload("res://coastal_craft.gd").new()
var dock:=preload("res://tide_art.gd").new()
var owner_game
var step:=0
var active:=false
const RunningWater:=preload("res://spring_runwater.gd")
var flowers:Array[Node3D]=[]
var headworks:=preload("res://spring_headworks.gd").new()
var wheel:Node3D
var channel_sections:Array[MeshInstance3D]=[]
var wheel_speed:=0.
var timber_finish:=ShaderMaterial.new()
var channel_age:=0.
var outfall:MeshInstance3D
var fall_height:=0.
var reveal_water:=false
var stroke_phase:=0.
var paddle_sound:=AudioStreamPlayer3D.new()
var rotor:=preload("res://spring_basin.gd").new()
var axle:Node3D
var cart_part:Node3D
var charge:=0.
var opening:=.20
var elapsed:=0.
var testing:=false
var pressure:=0.
var visitor:Node3D
var leaves:Array[Node3D]=[]
var planted:Array[Node3D]=[]
var orchard_flow:=preload("res://spring_orchard.gd").new()
var conduit:=preload("res://spring_conduit.gd").new()
var bridge_open:=0.
var citrus:Node3D
var juice_stall:Node3D
var fruit_meshes:Array[Node3D]=[]
var chart:=preload("res://spring_chart.gd").new()
var picked:=false
var baskets:=0
var intact:=6
var impact_count:=0
var night_stock:=false
var night_sales:=0
var income:=0
var road_point:=Vector2.ZERO
var road_yaw:=PI
var checkpoint:=Vector2.ZERO
var previous_pos:=Vector2.ZERO
var previous_yaw:=0.
var previous_speed:=0.
var turnaround:=0.
var turn_from:=0.
var board_note:=""
var note_time:=0.
var reading_well:=false
var gauge_caption:=false
var relay_receipt:=0
var ceremony:=0.
var cove:=preload("res://spring_cove.gd").new()
var wrapped:=false
var discovered:=false
var heat:=0.
var last_pos:=Vector2.ZERO
var shroud:Node3D
var transfer:=0.
var cargo_start:=Vector3.ZERO
var lift_orientation:=Quaternion.IDENTITY
var shower:=preload("res://spring_shower.gd").new()
var potter:Node3D
var loading_part:Node3D
var stop_labels:Array[Label3D]=[]
var inspection:=0.
var admire:=0.
var garden_worker:Node3D
var speaker:=AudioStreamPlayer3D.new()
var local_trade:=0
var port_trade:=0
var relay_trips:=0
var relay_box:Node3D
var relay_boatman:Node3D
var relay_loading:=0.
var relay_start:=Vector3.ZERO
const STRANDED:=Vector2(137,3.4)
const MOORING:=WHEEL_BASE+Vector2(5.2,-1.8)
var river=preload("res://spring_river_trail.gd").new()
var shoal:=preload("res://spring_shoal.gd").new()
var skiff=preload("res://spring_river_skiff.gd").new()
var rescued:=false
var saved_wake:Dictionary={}
var saved_boat:=Vector2.ZERO
var saved_boat_yaw:=0.
var settling_from:=Vector2.ZERO
var cart_pour:=preload("res://ewer_stream.gd").new()
var drive_age:=0.
var cart_ewer_mouth:Node3D
var spring_face:Node3D
var river_hand:Node3D
var mooring_pool:MeshInstance3D
var river_sound:=AudioStreamPlayer3D.new()
var spill_sound:=AudioStreamPlayer3D.new()

func save_state(cfg:ConfigFile)->void:
	if active and step==1:
		saved_wake=river.export_wake()
		saved_boat=skiff.location
		saved_boat_yaw=skiff.rotation.y
	elif step!=1:
		saved_wake={}
	cfg.set_value("spring","wake",saved_wake)
	cfg.set_value("spring","skiff_point",saved_boat)
	cfg.set_value("spring","skiff_yaw",saved_boat_yaw)
	for key in ["step","picked","baskets","intact","income","night_stock","night_sales","road_point","road_yaw","local_trade","port_trade","relay_trips","wrapped","heat","discovered","rescued"]:
		cfg.set_value("spring",key,get(key))

func load_state(cfg:ConfigFile)->void:
	var wake=cfg.get_value("spring","wake",{})
	saved_wake=wake if wake is Dictionary else {}
	var boat_point=cfg.get_value("spring","skiff_point",Vector2.ZERO)
	saved_boat=boat_point if boat_point is Vector2 and boat_point.is_finite() else Vector2.ZERO
	saved_boat_yaw=float(cfg.get_value("spring","skiff_yaw",0.))
	rescued=bool(cfg.get_value("spring","rescued",false))
	step=clampi(cfg.get_value("spring","step",0),0,4)
	channel_age=4. if step>=3 else 0.
	reveal_water=false
	discovered=bool(cfg.get_value("spring","discovered",false))
	wrapped=bool(cfg.get_value("spring","wrapped",false))
	heat=clampf(cfg.get_value("spring","heat",0.),0.,1.)
	night_stock=bool(cfg.get_value("spring","night_stock",false))
	night_sales=maxi(0,cfg.get_value("spring","night_sales",0))
	picked=step==4 and cfg.get_value("spring","picked",false)
	intact=clampi(cfg.get_value("spring","intact",6),0,6)
	for key in ["baskets","income","local_trade","port_trade","relay_trips"]:set(key,maxi(0,cfg.get_value("spring",key,0)))
	road_point=cfg.get_value("spring","road_point",Vector2.ZERO)
	road_yaw=cfg.get_value("spring","road_yaw",PI)

func stamp()->void:
	road_point=owner_game.pos;road_yaw=owner_game.heading
	checkpoint=road_point;owner_game.file_postmarks()

var route_card:=preload("res://route_cab_card.gd").new()
var original_card:Dictionary={}

func style_water_order()->void:
	for label:Label in [owner_game.title,owner_game.info]:
		var look:Dictionary={}
		for field in [&"theme_override_styles/normal",&"theme_override_colors/font_color",&"theme_override_fonts/font"]:
			look[field]=label.get(field)
		original_card[label]=look
		route_card.dress(label,"title" if label==owner_game.title else "note")
	route_card.subject=""

func restore_water_order()->void:
	for label:Label in original_card:
		for field:StringName in original_card[label]:
			label.set(field,original_card[label][field])
	original_card.clear()
	owner_game.info.show()

func leave(show_board:=true)->void:
	restore_water_order()
	reading_well=false;gauge_caption=false;relay_receipt=0;note_time=0.
	owner_game.controls.show()
	chart.hide();stamp();transfer=0.;headworks.cable.hide();cart_part.rotation=Vector3.ZERO;cart_part.position=Vector3(-1.,1.23,0);active=false;testing=false;charge=0.;ceremony=0.
	owner_game.pos=previous_pos;owner_game.heading=previous_yaw;owner_game.speed=previous_speed
	owner_game.camera_yaw=previous_yaw;owner_game.altitude=owner_game.land.ground(previous_pos)
	owner_game.update_pose(1.);refresh()
	if show_board:owner_game.open_board()
	if owner_game.stage=="signed":owner_game.receipt.show()

func fruit_bin(parent:Node3D,at:Vector3)->Node3D:
	var bin:=a.group(parent,at)
	a.box(bin,Vector3.UP*.08,Vector3(1.48,.15,1.04),"#98704a")
	for x in [-.69,.69]:
		for z in [-.47,.47]:a.box(bin,Vector3(x,.32,z),Vector3(.09,.63,.09),"#9d7950")
	for z in [-.49,.49]:
		for j in 2:a.box(bin,Vector3(0,.24+j*.21,z),Vector3(1.42,.14,.07),"#c4a074")
	for j in 6:
		var piece:=a.group(bin,Vector3((j%3-1)*.43,.37,(j/3-.5)*.44))
		a.ball(piece,Vector3.ZERO,Vector3.ONE*.39,"#e89946",true)
		a.ball(piece,Vector3(.06,.19,0),Vector3(.16,.052,.083),"#69865c",true)
		if parent==owner_game.truck:fruit_meshes.append(piece)
	return bin


func setup(g)->void:
	owner_game=g
	add_child(river);river.setup(g.land)
	river.add_child(shoal);shoal.build(a)
	add_child(skiff);skiff.setup(g,STRANDED)
	mooring_pool=a.cyl(self,g.land.surface(MOORING)+Vector3.UP*.12,2.35,2.35,.08,"#499caa",40)
	mooring_pool.scale.z=.68
	chart.job=self;g.title.get_parent().add_child(chart);chart.z_index=80
	add_child(shower);shower.prepare(g)
	var span:=a.group(self,Vector3(153,0,3.5))
	for side in [-1.,1.]:
		var abutment:=a.group(span,Vector3(side*7.1,-.04,0))
		var leaf:=a.group(abutment);leaves.append(leaf)
		for plank in 16:
			a.box(leaf,Vector3(-side*(plank+.5)*.44,-.13,0),Vector3(.42,.23,4.8),"#b79668" if plank%3 else "#c4a674")
		for z in [-2.32,2.32]:
			a.beam(leaf,Vector3(0,-.30,z),Vector3(-side*7.,-.30,z),.14,"#657871")
			a.column(abutment,Vector3(side*.48,-1.0,z),3.0)
		leaf.rotation.z=-side*1.08
	bridge_open=1. if step>=4 else 0.
	for j in 11:
		var orchard:=a.group(self,g.land.surface(Vector2(31+j*1.3+.23*sin(j),16.7+1.12*(j%2)+.36*sin(j*2.3))))
		var soil_pos:Vector3=orchard.position+Vector3(0,-1.44,.01)
		var terrace_stone:=a.box(self,soil_pos,Vector3(1.81,2.99,3.93),"#a69774")
		terrace_stone.material_override=preload("res://quarry_stone.gd").blocks("#ae9e81","#86785f")
		var soil:=a.box(self,orchard.position+Vector3.UP*.04,Vector3(1.79,.14,3.89),"#877b54")
		orchard.position.y+=.075
		orchard.rotation.y=j*1.71
		orchard.scale=Vector3.ONE*(.92+.15*sin(j*2.8+.6))
		var trunk:=a.beam(orchard,Vector3.ZERO,Vector3(.15,1.85,0),.13,"#7b624c")
		for k in 3:
			var angle:=k*2.4+j
			var point:=Vector3(cos(angle)*.56,1.73+k*.16,sin(angle)*.55)
			a.beam(orchard,Vector3.UP*1.15,point,.08,"#806242")
			var crown:=preload("res://mediterranean_canopy.gd").fruit_cluster(j*3+k)
			orchard.add_child(crown);crown.position=point;crown.rotation.y=angle
			planted.append(crown)
			var stem:=preload("res://mediterranean_canopy.gd").fruit_anchor(j*3+k).rotated(Vector3.UP,angle)
			var citrus:=a.ball(orchard,point+stem,Vector3.ONE*.31,"#e29a36",true);planted.append(citrus)
	var shed:=a.group(self,g.land.surface(g.WIND_DOCK+Vector2(-2.3,2.85)))
	a.box(shed,Vector3.UP*.44,Vector3(1.65,.88,.87),"#977759")
	loading_part=a.group(shed,Vector3(0,.91,0));make_pin(loading_part)
	potter=a.courier(shed);potter.position=Vector3(-1.28,0,-.04)
	preload("res://zephyr_people.gd").new().costume(potter,"miller")
	stop_labels.append(cove.label(shed,Vector3(-.1,2.14,0),"渠匠 · 泉眼待运"))
	var spring:=a.group(self,g.land.surface(WHEEL_BASE))
	# The masonry plinth carries the mill and defines the back of the lay-by.
	var plinth:=a.box(spring,Vector3(-.6,.17,-.87),Vector3(7.5,.48,2.46),"#b29c7e")
	plinth.material_override=preload("res://quarry_stone.gd").blocks("#b6a386","#796d5e")
	cove.splash_stones.append(plinth)
	g.land.obstacles(WHEEL_BASE+Vector2(-.6,-.87),Vector2(3.75,1.23))
	for j in 5:
		var arch_x:float=(j-2)*4.1
		var arch:=dock.arch(spring,Vector3(arch_x,-.28-j*.07,0),1.78,2.08,.95,0.,spring.global_position.y-.24)
		for side in [-1.,1.]:
			var foot:=WHEEL_BASE+Vector2(arch_x+side*1.99,0)
			g.land.obstacles(foot,Vector2(.28,.57))
			var floor_y:float=g.land.ground(foot) if foot.y<g.land.coast_edge(foot.x)-.8 else -3.
			var depth:=maxf(.28,arch.global_position.y-floor_y+.4)
			var leg:=a.box(arch,Vector3(side*1.99,-depth*.5,0),Vector3(.52,depth,1.06),"#b6a48b")
			leg.material_override=preload("res://quarry_stone.gd").blocks("#b5a48d","#817768")
			preload("res://quarry_stone.gd").set_waterline(leg,spring.global_position.y-.24)
			a.box(arch,Vector3(side*1.99,.05,0),Vector3(.61,.18,1.15),"#c9b898")
		var channel_bed:=a.box(arch,Vector3(0,4.38,0),Vector3(4.12,.28,1.18),"#b79c72")
		channel_bed.material_override=preload("res://quarry_stone.gd").blocks("#aa9271","#786954")
		for side in [-1,1]:a.box(arch,Vector3(0,4.66,side*.52),Vector3(4.11,.36,.16),"#d1b88b")
		var stream:=a.box(arch,Vector3(0,4.68,0),Vector3(4.1,.10,.88),"#55baba");channel_sections.append(stream)
		stream.material_override=RunningWater.material(0,-1. if j<2 else 1.)
		stream.visible=step>=3
	build_outfall(spring, g.land)
	wheel=a.group(spring,Vector3(.3,2.35,-1.18))
	timber_finish.shader=preload("res://spring_wheel_wood.gdshader")
	timber_finish.set_shader_parameter("timber",preload("res://art/westwind_timber.jpg"))
	timber_finish.set_shader_parameter("center",wheel.global_position)
	timber_finish.set_shader_parameter("oil",Color("#aa805a"))
	preload("res://spring_wheel_rims.gd").rails(wheel,timber_finish)
	for j in 12:
		var spoke:=a.group(wheel);spoke.rotation.z=j*TAU/12
		var arm:=a.box(spoke,Vector3.UP*.99,Vector3(.13,1.98,.19),"#b08b5b")
		arm.material_override=timber_finish
		var paddle:=a.box(spoke,Vector3.UP*1.94,Vector3(.66,.16,.66),"#907355")
		paddle.material_override=timber_finish
		var rim_joint:=a.cyl(spoke,Vector3(0,1.91,-.23),.09,.09,.09,"#bc9964",8)
		rim_joint.rotation.x=PI/2
		a.box(spoke,Vector3(.03,1.84,-.31),Vector3(.61,.23,.07),"#755e43").rotation.z=.11
		var brace:=a.group(spoke,Vector3(0,1.37,-.12))
		a.beam(brace,Vector3.ZERO,Vector3(.41,.43,0),.056,"#a08055")
	var strap:=a.ring(wheel,Vector3(0,0,-.14),.59,.072,"#aa8960")
	strap.rotation.x=PI/2
	var hub:=a.cyl(wheel,Vector3.ZERO,.31,.31,.68,"#b9a068");hub.rotation.x=PI/2
	axle=a.group(spring,Vector3(.3,2.35,-1.67));axle.rotation.y=PI
	var mounted_face:=make_pin(axle)
	add_child(cove);cove.setup(g,spring)
	headworks.build(spring)
	g.land.obstacles(WHEEL_BASE+Vector2(-1.48,-2.16),Vector2(1.01,.635))
	headworks.connect_source(mounted_face.get_node("Ewer/Mouth"))
	add_child(speaker);speaker.stream=preload("res://audio/spring_flow.wav");speaker.position=wheel.global_position;speaker.max_distance=24.;speaker.unit_size=7.;speaker.volume_db=-14.
	cove.spill.add_child(spill_sound)
	spill_sound.stream=preload("res://audio/spring_gate_spill.wav")
	spill_sound.unit_size=7.;spill_sound.max_distance=24.;spill_sound.volume_db=-46.
	add_child(paddle_sound)
	paddle_sound.stream=preload("res://audio/wheel_paddle.wav")
	paddle_sound.position=wheel.global_position
	paddle_sound.max_distance=21.
	paddle_sound.unit_size=6.
	var cistern:=a.group(self,g.land.surface(GARDEN+Vector2(5.2,6.7)))
	add_child(conduit);conduit.build(a,g.land,cistern)
	var sockets:=preload("res://quarry_stone.gd").blocks("#aa9880","#807465")
	var terrace:=a.box(cistern,Vector3(0,-.23,.50),Vector3(8.5,.52,5.2),"#cfad87")
	terrace.material_override=sockets
	for side in [-1.,1.]:
		a.box(cistern,Vector3(side*4.05,.20,.3),Vector3(.4,.52,4.75),"#bea180")
		a.cyl(cistern,Vector3(side*4.04,.59,-1.38),.34,.39,.66,"#bf835d")
		a.prop(cistern,"garden/plant_bushDetailed",Vector3(side*4.04,.87,-1.38),.72,.3)
	stop_labels.append(cove.label(spring,Vector3(0,5.42,0),"渠首水轮"))
	stop_labels.append(cove.label(cistern,Vector3(.0,2.75,.10),"月桂园蓄水池"))
	for k in 10:
		var blossom:=a.prop(cistern,"garden/flower_yellowB" if k%3 else "garden/flower_purpleA",Vector3(-3.36+k*.74,.18,2.38),.50+.08*(k%3),k*.78)
		flowers.append(blossom)
	var pool:=a.cyl(cistern,Vector3.UP*.23,1.87,1.93,.47,"#cfaa80",32)
	pool.material_override=sockets
	var rim:=a.ring(pool,Vector3.UP*.29,1.88,.10,"#ccb899")
	rim.material_override=sockets
	var blue_band:=a.cyl(pool,Vector3.UP*.138,1.92,1.93,.075,"#537c76",48)
	blue_band.material_override=cove.glaze("#658880",.22)
	var orchard_surface:=a.cyl(cistern,Vector3.UP*.48,1.76,1.76,.045,"#64b8b2",32)
	for j in 4:
		var at:=Vector3((j-1.5)*2.12,0,2.3)
		a.box(cistern,at,Vector3(2.11,.4,1.06),"#ad865e")
		var foliage:=a.group(cistern,at+Vector3.UP*.2);craft.plant(foliage,Vector3.ZERO,4+j,true);flowers.append(foliage)
	visitor=a.courier(cistern);visitor.position=Vector3(2.4,0,-.66)
	preload("res://zephyr_people.gd").new().costume(visitor,"baker")
	garden_worker=a.courier(cistern);garden_worker.position=Vector3(-2.55,.1,-.48)
	preload("res://zephyr_people.gd").new().costume(garden_worker,"priest")
	var pitcher:=a.jar(garden_worker,Vector3(.35,.85,.24),.37,"#b87750")
	orchard_surface.material_override=RunningWater.material(2)
	orchard_flow.setup(planted,orchard_surface,pitcher)
	orchard_flow.plant_beds(flowers)
	a.jar(cistern,Vector3(2.68,0,-1.4),.65,"#bd7751")
	citrus=fruit_bin(g.truck,Vector3(-1.12,1.12,0))
	relay_box=fruit_bin(skiff.keel,Vector3(-.29,.35,0))
	relay_box.scale=Vector3.ONE*.78
	relay_boatman=a.courier(self)
	preload("res://bell_household.gd").new().dress(relay_boatman,true)
	relay_boatman.position=g.land.surface(MOORING+Vector2(1.9,-1.3))
	relay_boatman.rotation.y=PI*.73
	shroud=a.group(citrus,Vector3(0,.56,-.27))
	for j in 6:
		a.box(shroud,Vector3((j-2.5)*.23,0,0),Vector3(.24,.054,.53),"#61959a" if j%2 else "#d5c99f")
	juice_stall=a.group(self,g.land.surface(g.WIND_DOCK+Vector2(2.4,-1.42)))
	a.box(juice_stall,Vector3.UP*.68,Vector3(2.8,1.35,.93),"#7c9e8b")
	craft.cloth(juice_stall,Vector3(0,3.0,-.55),3.2,"#c47e46")
	for x in [-1.4,1.4]:a.beam(juice_stall,Vector3(x,0,-.45),Vector3(x,3,-.45),.065,"#825f47")
	fruit_bin(juice_stall,Vector3(0,1.38,0))
	var merchant:=a.courier(juice_stall);merchant.position=Vector3(-1.72,0,0)
	preload("res://zephyr_people.gd").new().costume(merchant,"baker")
	craft.barrel(juice_stall,Vector3(1.49,0,.18),.76)
	cove.tile(juice_stall,Vector3(.0,.68,.56),.79,0.)
	cart_part=a.group(g.truck,Vector3(-1.0,1.23,0));spring_face=make_pin(cart_part)
	river_hand=spring_face.get_node("RiverHand")
	cart_ewer_mouth=spring_face.get_node("Ewer/Mouth")
	add_child(cart_pour);cart_pour.hide()
	cart_part.add_child(river_sound)
	river_sound.stream=preload("res://audio/spring_ewer_pour.wav")
	river_sound.unit_size=5.;river_sound.max_distance=32.;river_sound.volume_db=-8.
	rotor.build(cistern)
	refresh()

func build_outfall(head:Node3D,land)->void:
	var lip:=Vector3(10.22,4.16,0.)
	var impact:=WHEEL_BASE+Vector2(lip.x+.75,0.)
	var floor_y:float=land.ground(impact) if impact.y<land.coast_edge(impact.x) else -2.46
	fall_height=maxf(1.,head.global_position.y+lip.y-floor_y)
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 16:
		for corner:Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
			var y:float=(row+corner.y)/16.
			surface.set_uv(Vector2(corner.x,y))
			surface.set_normal(Vector3.RIGHT)
			surface.add_vertex(Vector3(0,-y,(corner.x-.5)*(.76+y*.30)))
	outfall=MeshInstance3D.new()
	head.add_child(outfall)
	outfall.mesh=surface.commit()
	outfall.position=lip
	var sheet:=ShaderMaterial.new()
	sheet.shader=preload("res://canal_fall.gdshader")
	outfall.material_override=sheet
	outfall.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	outfall.hide()

func make_pin(n:Node3D)->Node3D:
	a.ring(n,Vector3.UP*.48,.51,.12,"#c49653").rotation.x=PI/2
	for i in 8:
		var bar:=a.group(n,Vector3.UP*.48);bar.rotation.z=i*PI/4
		a.box(bar,Vector3.UP*.27,Vector3(.10,.54,.13),"#c89b55")
	a.beam(n,Vector3(0,.48,-.38),Vector3(0,.48,.38),.12,"#71968b")

	return preload("res://spring_eye.gd").new().build(a,n)

func gauge_view()->Transform3D:
	var focus:Vector3=cove.gauge.global_position+Vector3(1.05,1.43,-.62)
	# Keep the camera in the workman's aisle between the dial and parked cab.
	# If a driver noses into the corner, approach from the side of the stonework.
	var cab_bounds:=AABB(Vector3(-2.45,-.1,-1.25),Vector3(5.0,3.35,2.5))
	var local_dial:Vector3=owner_game.truck.to_local(focus)
	for offset:Vector3 in [Vector3(2.38,1.40,-4.24),Vector3(2.14,1.31,-3.38),Vector3(.73,2.01,-3.46),Vector3(-2.45,1.60,-2.75),Vector3(-2.85,2.2,-1.7),Vector3(.1,3.15,-2.0)]:
		var eye:=focus+offset
		if cab_bounds.intersects_segment(owner_game.truck.to_local(eye),local_dial)==null:
			return Transform3D(Basis.looking_at(-offset,Vector3.UP),eye)
	var overhead:=Vector3(0,3.35,-1.85)
	return Transform3D(Basis.looking_at(-overhead,Vector3.UP),focus+overhead)

func pour_into_trail(game,dt:float)->void:
	var wet:=false
	var impact:=Vector3.ZERO
	var crest:=Vector3.ZERO
	if river.ready_water():
		# Find exposed water, including after a turn. The newest footprint at rest
		# is usually hidden beneath the truck. Its position still drives boat contact.
		for i in 12:
			var surface:Vector3=game.land.surface(river.follow_point(i*.48))+Vector3.UP*.11
			var at:Vector3=game.truck.to_local(surface)
			var past_tail:=at.x< -3.53
			var off_side:=absf(at.z)>1.51 and at.x<-.78
			if not (past_tail or off_side):continue
			var edge:=Vector3(-3.26,1.89,clampf(at.z,-1.05,1.05)) if past_tail else Vector3(clampf(at.x,-2.85,-.90),1.89,signf(at.z)*1.34)
			impact=surface
			crest=game.truck.to_global(edge)
			wet=true
			break
	cart_pour.visible=wet
	var jar:=cart_ewer_mouth.get_parent() as Node3D
	jar.rotation.z=lerp_angle(jar.rotation.z,-.80 if wet else -.12,1.-exp(-dt*6.))
	if wet:
		cart_pour.connect_ends(cart_ewer_mouth.global_position,impact,crest)
		river_sound.global_position=cart_ewer_mouth.global_position.lerp(impact,.35)
	if wet and not river_sound.playing:river_sound.play()
	elif not wet and river_sound.playing:river_sound.stop()

func refresh()->void:
	river.visible=active and step==1
	skiff.visible=active and step>=1
	mooring_pool.visible=active and rescued and step>=2
	if step>=2 and rescued and transfer<=0.:skiff.moor_at(MOORING)
	if not river.visible:cart_pour.hide()
	if not river.visible:
		river.reset_trail()
		river_sound.stop()
	orchard_flow.pose(step>=4,ceremony)
	conduit.present(elapsed,step,channel_age,ceremony)
	owner_game.land.spring_bridge=step>=4 and bridge_open>.99
	shroud.visible=wrapped
	citrus.visible=active and picked
	relay_box.visible=active and rescued and step==4 and relay_trips>0 and not picked
	relay_boatman.visible=active and rescued and step==4
	for j in fruit_meshes.size():fruit_meshes[j].visible=j<intact
	juice_stall.visible=port_trade>0
	loading_part.visible=step==0;axle.visible=step>=2;cart_part.visible=step==1 and active


	rotor.fill(4.2-ceremony,step>=4)

func begin()->void:
	if owner_game.stage not in ["signed","pickup"] or is_instance_valid(owner_game.porter):return
	previous_pos=owner_game.pos;previous_yaw=owner_game.heading;previous_speed=owner_game.speed
	impact_count=owner_game.bumps
	style_water_order()
	active=true;owner_game.board.hide();owner_game.receipt.hide()
	var at:Vector2=owner_game.WIND_DOCK if step<2 else (HEAD if step==2 else GARDEN)
	owner_game.pos=at-Vector2(2,0) if road_point==Vector2.ZERO else road_point
	var blocked_start:Vector2=owner_game.WIND_DOCK-Vector2(2,0)
	if step<=1 and owner_game.pos.distance_to(blocked_start)<.6:owner_game.pos=Vector2(165.,9.)
	owner_game.heading=PI if road_point==Vector2.ZERO else road_yaw;owner_game.camera_yaw=owner_game.heading
	# Step two in an older save could begin on the carriageway or inside the new wheel.
	if owner_game.pos.distance_to(HEAD)<18. and (not owner_game.clear_for(owner_game.pos,owner_game.heading) or (step==2 and owner_game.pos.distance_to(Vector2(120,9))<6.)):
		owner_game.pos=HEAD;owner_game.heading=PI;owner_game.camera_yaw=PI
	elif not owner_game.clear_for(owner_game.pos,owner_game.heading):
		var shoulder:=Vector2(owner_game.pos.x,owner_game.land.path_z(owner_game.pos.x))
		if owner_game.clear_for(shoulder,PI):
			owner_game.pos=shoulder;owner_game.heading=PI;owner_game.camera_yaw=PI
	checkpoint=owner_game.pos;last_pos=checkpoint
	river.reset_trail()
	skiff.reset()
	drive_age=0.
	if step==1 and not saved_wake.is_empty():river.restore_wake(saved_wake)
	if rescued and step==1:
		var astern:=checkpoint-Vector2(cos(road_yaw),-sin(road_yaw))*5.
		skiff.resume_at(saved_boat if saved_boat.distance_to(checkpoint)<35. else astern)
		if is_finite(saved_boat_yaw):skiff.rotation.y=saved_boat_yaw
	owner_game.speed=0;owner_game.altitude=owner_game.land.ground(owner_game.pos)
	refresh();owner_game.update_pose(1.)

func advance()->void:
	step+=1;stamp();refresh();owner_game.audio.play_cue("win" if step==4 else "load")

func use()->void:
	if transfer>0. or testing or ceremony>0.:return
	if owner_game.pos.distance_to(cove.WELL)<6. and absf(owner_game.speed)<1.6:
		if reading_well:return
		reading_well=true;relay_receipt=0
		discovered=true;admire=3.1
		if picked:
			wrapped=true;heat=0.;board_note="泉女：「角上那只橘子给我藏好。好啦，布湿透了，回去揭开的时候还能闻见香呢。」"
		elif step<3:board_note="泉女：「我踮起脚也够不着那根闸杆。你替我开吧？浮子到了绿纹就松手，再开水可要往旁边跑啦。」"
		elif step==3:board_note="泉女：「我都走到园门口啦。偏那扇闸只认你的手，你去开，我在门底下等。」"
		else:board_note="泉女：「这两天，园里的小鸟都学会了。渴了就来我脚边喝，一声谢谢也不说。」"
		note_time=5.5;stamp();refresh();owner_game.audio.play_cue("page");return
	if absf(owner_game.speed)>1.6:return
	match step:
		0:
			if owner_game.pos.distance_to(owner_game.WIND_DOCK)<7.:advance();board_note="泉女：「抱紧一点，别让铜轮滚啦。我可不想头朝下到渠首。」";note_time=4.8
		1:
			if owner_game.pos.distance_to(HEAD)<=HEAD_WORK_RADIUS:
				cargo_start=cart_part.global_position;lift_orientation=cart_part.global_basis.get_rotation_quaternion();settling_from=skiff.location;transfer=1.6;advance()
				inspection=2.6;axle.hide();cart_part.show();owner_game.speed=0.
		2:
			if owner_game.pos.distance_to(HEAD)<=HEAD_WORK_RADIUS:inspection=0.;testing=true;owner_game.speed=0
		3:
			if owner_game.pos.distance_to(GARDEN)<6.:
				owner_game.wind_wallet+=24;ceremony=4.2;advance()
		4:
			if not picked and owner_game.pos.distance_to(GARDEN)<6.:
				relay_receipt=0;note_time=0.;picked=true;wrapped=false;heat=0.;intact=6;impact_count=owner_game.bumps;refresh();stamp();owner_game.audio.play_cue("grab")
			elif picked:
				var port:bool=owner_game.pos.distance_to(owner_game.WIND_DOCK)<6.
				var inn:bool=owner_game.pos.distance_to(owner_game.Map.LODGE)<6.
				var relay:=at_fruit_boat()
				if not (port or inn or relay):return
				var pay:=(12+intact*2+(4 if owner_game.north_beacon else 0)) if port else 5+intact
				if relay:
					pay=relay_pay()
					relay_trips+=1;relay_start=citrus.global_position;relay_loading=1.
					relay_box.global_position=relay_start
				if port or relay:port_trade+=1;night_stock=true
				else:local_trade+=1
				if wrapped and port:pay+=3
				income+=pay;baskets+=1;owner_game.wind_wallet+=pay;picked=false
				board_note=("海港果摊首次开张" if port and port_trade==1 else "鲜果已签收")+"　+%d 枚"%pay
				relay_receipt=pay if relay else 0
				if relay:board_note="船夫：那天是你的车带着我的河走。今儿换我带你的果子。" if relay_trips==1 else "船夫：老地方，港里见。上头这筐我给你搁阴凉处。"
				note_time=5.3 if relay else 4.;owner_game.audio.play_cue("win");refresh();stamp()

func at_fruit_boat()->bool:
	return rescued and step==4 and owner_game.pos.distance_to(MOORING)<=4.8

func relay_pay()->int:
	return 9+floori(intact*1.5)

func turn_cart()->void:
	if step!=4 or not active or turnaround>0. or absf(owner_game.speed)>1. or owner_game.pos.distance_to(GARDEN)>6.:return
	for i in 13:
		if not owner_game.clear_for(owner_game.pos,owner_game.heading+PI*i/12.):
			board_note="车尾离树太近 · 向泉台前的空地挪一点";note_time=2.8;return
	turn_from=owner_game.heading;turnaround=1.25;owner_game.speed=0.
	owner_game.audio.play_cue("load")

func tick(dt:float)->void:
	elapsed+=dt
	shower.tick(dt,owner_game,active)
	bridge_open=move_toward(bridge_open,1. if step>=4 else 0.,dt*.5)
	for j in leaves.size():leaves[j].rotation.z=(1. if j==0 else -1.)*(1.-smoothstep(0.,1.,bridge_open))*1.08
	owner_game.land.spring_bridge=step>=4 and bridge_open>.99
	headworks.feed(dt,testing,pressure,step)
	var flow_speed:=.95 if step>=3 else (maxf(pressure,0.)*2.8*smoothstep(.83,1.,headworks.flow_reach) if testing else 0.)
	wheel_speed=move_toward(wheel_speed,flow_speed,dt*1.15)
	wheel.rotation.z+=dt*wheel_speed
	if active:timber_finish.set_shader_parameter("water_amount",clampf(wheel_speed,0.,1.))
	stroke_phase+=dt*wheel_speed
	if stroke_phase>=TAU/12.:
		stroke_phase=fmod(stroke_phase,TAU/12.)
		if active and owner_game.pos.distance_to(HEAD)<22.:
			paddle_sound.pitch_scale=.87+minf(.33,wheel_speed*.17)
			paddle_sound.volume_db=-14.+minf(5.,wheel_speed*3.)
			paddle_sound.play()
	if step>=3:
		channel_age+=dt
		for i in channel_sections.size():
			var reach:=clampf((channel_age-.33*absf(i-2))/.45,0.,1.)
			var section:=channel_sections[i]
			section.visible=reach>.005
			section.scale.x=maxf(.001,4.1*reach)
			section.position.x=signf(i-2)*2.05*(reach-1.)
		var plunge:=clampf((channel_age-1.1)/.58,0.,1.)
		outfall.visible=plunge>0.
		outfall.scale.y=maxf(.001,fall_height*plunge*plunge)
	rotor.fill(4.2-ceremony,step>=4)
	conduit.present(elapsed,step,channel_age,ceremony)
	cove.tick(elapsed,pressure,opening,step,testing,charge/2.4)
	if active:headworks.present(opening,step,testing,transfer,cart_part,channel_age,cove.float_marker,elapsed)
	if testing or step>=3:
		if not speaker.playing:speaker.play()
	elif speaker.playing:speaker.stop()
	speaker.pitch_scale=.80+.48*pressure if testing else 1.
	speaker.volume_db=lerpf(-34.,-12.,smoothstep(.08,.68,pressure)) if testing else -14.
	var spill_gain:=lerpf(-18.,-4.,smoothstep(.72,1.,pressure)) if active and testing and cove.spill.visible else -46.
	spill_sound.volume_db=move_toward(spill_sound.volume_db,spill_gain,dt*85.)
	if spill_gain>-46. and not spill_sound.playing:spill_sound.play()
	elif spill_sound.volume_db<=-46. and spill_sound.playing:spill_sound.stop()
	for j in stop_labels.size():stop_labels[j].visible=active and ceremony<=0. and ((j==0 and step==0) or (j==1 and step in [1,2]) or (j==2 and step>=3))
	garden_worker.get_node("ArmR").rotation.x=-.54+.15*sin(elapsed*1.7)
	if not active:return
	var g=owner_game
	if chart.visible:chart.queue_redraw();return
	if step==1:
		var outlet:Vector3=cart_part.to_global(Vector3(-.7,0,0))
		river.tick(dt,Vector2(outlet.x,outlet.z))
		shoal.swim(river,g.land,elapsed)
		drive_age+=dt
		skiff.tick(dt,river)
		spring_face.position.y=.32+.09*sin(elapsed*3.)
		# The passenger turns toward the person whose boat can take this water.
		var local_boat:=cart_part.to_local(skiff.global_position)
		var attention:=1.-smoothstep(8.,19.,skiff.location.distance_to(g.pos))
		var bearing:=atan2(local_boat.x,local_boat.z)
		spring_face.rotation.y=lerp_angle(spring_face.rotation.y,bearing,attention*(1.-exp(-3.*dt)))
		river_hand.rotation.z=attention*(.7+.24*sin(elapsed*3.))
		pour_into_trail(g,dt)
		if skiff.afloat and not rescued:
			rescued=true;stamp()
			var splash:=AudioStreamPlayer3D.new()
			skiff.add_child(splash)
			splash.stream=preload("res://audio/blue_quay_rope.wav")
			splash.unit_size=7.;splash.volume_db=-5.;splash.pitch_scale=.86
			splash.finished.connect(splash.queue_free);splash.play()
	if turnaround>0.:
		turnaround=maxf(0.,turnaround-dt);g.heading=turn_from+PI*smoothstep(0.,1.25,1.25-turnaround)
		if turnaround<=0.:stamp()
	var distance:=last_pos.distance_to(g.pos);last_pos=g.pos
	if picked and not wrapped and g.pos.x>48. and g.pos.x<133. and distance<2.:
		var shaded:bool=g.pos.y>17.
		heat=clampf(heat+distance*(-.035 if shower.wetness>.28 else (-.028 if shaded else .019)),0.,1.)
		if heat>=1. and intact>0:
			heat=.33;intact-=1;board_note="热风晒软一筐 · 走海湾背阴的小路能给果子降温";note_time=3.;refresh();stamp()
	if transfer>0.:
		transfer=maxf(0.,transfer-dt)
		var u:=1.-transfer/1.6
		if rescued:skiff.moor_at(settling_from.lerp(MOORING,smoothstep(0.,.60,u)),u)
		var swing:=smoothstep(.12,.83,u)
		var lift:=smoothstep(0.,.34,u)*(1.-smoothstep(.71,.98,u))
		cart_part.global_position=cargo_start.lerp(axle.global_position,swing)+Vector3.UP*lift*.98
		cart_part.global_basis=Basis(lift_orientation.slerp(axle.global_basis.get_rotation_quaternion(),swing))
		spring_face.rotation.y=lerp_angle(spring_face.rotation.y,0.,1.-exp(-dt*8.))
		if transfer<=0.:
			cart_part.rotation=Vector3.ZERO;cart_part.position=Vector3(-1.,1.23,0);refresh()

	if g.pos.distance_to(checkpoint)>10.:stamp()
	if picked and g.bumps>impact_count:
		intact=maxi(0,intact-1);board_note="鲜果受碰 · 余下 %d 筐完好"%intact;note_time=2.2;refresh();stamp()
	impact_count=g.bumps
	if reading_well and (g.pos.distance_to(cove.WELL)>=6. or absf(g.speed)>.65):
		reading_well=false;note_time=0.
	if not reading_well and not (relay_receipt>0 and at_fruit_boat() and absf(g.speed)<.65):
		note_time=maxf(0.,note_time-dt)
	if note_time<=0.:relay_receipt=0
	g.day_button.hide();g.night_button.hide();g.book_button.hide();g.info.show()
	if testing:
		var hand:=float(Input.is_key_pressed(KEY_D))-float(Input.is_key_pressed(KEY_A))
		opening=clampf(opening+hand*dt*.58,0.,1.)
		pressure=opening+.11*sin(elapsed*1.75)
		charge=clampf(charge+dt*(1. if pressure>=.46 and pressure<=.72 else -.60),0.,2.4)
		if charge>=2.39:
			testing=false
			channel_age=0.
			reveal_water=true
			advance()
	g.title.show();g.title.text="泉神的旱季　/　西湾引水"
	var target:Vector2=g.WIND_DOCK if step==0 else (HEAD if step<=2 else GARDEN)
	var dist:float=g.pos.distance_to(target)
	var in_reach:bool=dist<6. if step not in [1,2] else dist<=HEAD_WORK_RADIUS
	g.info.text=["月桂园断水了。去蓝棚接泉女的泉眼。","把泉眼送到连拱水轮","给主渠通水","赶去月桂园放水","月桂园重新开泉 · 公共运费 24 枚"][step]
	g.controls.visible=step==0 and absf(g.speed)<.6
	g.controls.text="W/S 驾车　 A/D 转向　 Tab 引水图"
	if g.bell_record.get("canal_stop",false) and g.at_coast_return():
		g.controls.show();g.controls.text="F　回白帆港公路"
	g.port_caption.show()
	if step==1:
		var scene_weight:=smoothstep(113.,119.,g.pos.x)*(1.-smoothstep(148.,159.,g.pos.x))
		var focus:Vector3=g.truck.position+Vector3.UP*.95
		var boat_weight:=1.-smoothstep(10.,19.,skiff.location.distance_to(g.pos))
		focus=focus.lerp(skiff.global_position+Vector3.UP*.7,.32*boat_weight)
		if river.ready_water():
			var water_head:Vector3=g.land.surface(river.head_position())
			focus=focus.lerp(water_head+Vector3.UP*.25,.13*boat_weight)
		var eye:=Vector3(5.0,8.8,-13.0)
		g.cam.global_transform=g.cam.global_transform.interpolate_with(Transform3D(Basis.looking_at(-eye,Vector3.UP),focus+eye),scene_weight)
	if testing:
		g.controls.hide()
		g.cam.global_transform=gauge_view()
	else:
		g.port_caption.text=["E 装走泉眼","E 安放泉眼","E 接手闸杆","E 打开园闸","E 返回委托簿"][step] if in_reach else ["回蓝棚码头找渠匠","向西过河，循陶画找渠首连拱","回到连拱下的水轮","沿路向西，寻找月桂园石泉",""][step]
		if in_reach and absf(g.speed)>1.6:g.port_caption.text="先把车停稳，再下车作业。"

	if step==1:
		g.controls.visible=drive_age<2.8 and not in_reach
		g.port_caption.visible=in_reach or note_time>0.
	if step==4:
		if relay_loading>0.:
			relay_loading=maxf(0.,relay_loading-dt)
			var u:=smoothstep(0.,1.,1.-relay_loading)
			relay_box.global_position=relay_start.lerp(skiff.keel.to_global(Vector3(-.29,.35,0)),u)+Vector3.UP*sin(PI*u)*.68
		g.info.text="月桂园果运　·　已送 %d 篮　收入 %d 枚"%[baskets,income]
		if picked:
			var port_dist:=roundi(g.pos.distance_to(g.WIND_DOCK))
			var inn_dist:=roundi(g.pos.distance_to(g.Map.LODGE))
			g.port_caption.text=""
			if minf(g.pos.distance_to(g.WIND_DOCK),g.pos.distance_to(g.Map.LODGE))<6.:g.port_caption.text="E 卸下鲜果　·　完好果筐 %d / 6"%intact if absf(g.speed)<=1.6 else "果摊到了，刹住车再卸货。"
			if at_fruit_boat():g.port_caption.text="E 托船捎果进港　·　%d 枚"%relay_pay() if absf(g.speed)<=1.6 else "船夫在泊位等你停稳"
		else:g.port_caption.text="E 装月桂园鲜果　·　可送客舍或海港" if g.pos.distance_to(GARDEN)<6. else "返回月桂园装下一篮　 Esc 回委托簿"
		if note_time>0.:g.port_caption.text=board_note
		if ceremony>0.:
			g.controls.hide()
			ceremony=maxf(0.,ceremony-dt)
			orchard_flow.pose(true,ceremony)
			var focus:=rotor.global_position+Vector3.UP*.65
			focus=focus.lerp(orchard_flow.pool.global_position+Vector3(-1.05,.66,1.50),smoothstep(1.1,2.9,4.2-ceremony))
			var offset:=Vector3(2.1,4.37,-7.9)
			var pose:=Transform3D(Basis.looking_at(-offset,Vector3.UP),focus+offset)
			var blend:=smoothstep(0.,.46,ceremony)*(1.-smoothstep(3.54,4.2,ceremony))
			g.cam.transform=g.cam.transform.interpolate_with(pose,blend)
			if ceremony<=0.:
				board_note="园闸开了　·　引水运费 +24 枚";note_time=4.2

	if picked and active:
		g.info.text+="　·　"+("泉水湿布" if wrapped else ("暑气渐重" if heat>.65 else "鲜果完好 %d/6"%intact))
	if active and g.pos.distance_to(cove.WELL)<6.:
		g.port_caption.text="E 借泉水浸湿护果布" if picked else "E 拜访海湾泉眼"
	if note_time>0.:g.port_caption.text=board_note

	if picked and g.pos.distance_to(GARDEN)<6. and ceremony<=0. and note_time<=0.:g.port_caption.text="Q 请园工调头　·　客舍在西，果港在东"

	var fresh_leg:=route_card.reading(str(step),g.clock)
	g.info.visible=fresh_leg or (in_reach and transfer<=0. and not testing and ceremony<=0.) or picked
	if not testing and transfer<=0. and note_time<=0. and ceremony<=0.:
		var nearby_well:bool=g.pos.distance_to(cove.WELL)<6.
		var can_deliver_fruit:bool=picked and minf(g.pos.distance_to(g.WIND_DOCK),g.pos.distance_to(g.Map.LODGE))<6.
		g.port_caption.visible=nearby_well or can_deliver_fruit or (picked and at_fruit_boat()) or (in_reach and not picked) or (picked and g.pos.distance_to(GARDEN)<6.)
	if active and step!=1 and not testing and inspection<=0. and g.pos.distance_to(HEAD)<10. and absf(g.speed)<1.8:
		var weight:float=1.-smoothstep(4.,10.,g.pos.distance_to(HEAD))
		var center:Vector3=wheel.global_position.lerp(g.truck.global_position+Vector3.UP*.8,.53)
		var eye:=Vector3(-4.8,8.4,-7.7)
		g.cam.transform=g.cam.transform.interpolate_with(Transform3D(Basis.looking_at(-eye,Vector3.UP),center+eye),weight)
	if inspection>0.:
		inspection=maxf(0.,inspection-dt)
		var center:Vector3=wheel.global_position.lerp(g.truck.global_position+Vector3.UP,.48)
		var eye:=Vector3(-4.8,8.4,-7.7)
		var lift_focus:Vector3=axle.global_position+Vector3(-.3,.82,-.18)
		if transfer>0.:
			lift_focus=cart_part.global_position.lerp(lift_focus,.56)+Vector3.UP*.40
		var work_eye:=Vector3(2.1,2.2,-6.1)
		var blend:=smoothstep(0.,.48,2.6-inspection)*smoothstep(0.,.50,inspection)
		g.cam.transform=Transform3D(Basis.looking_at(-eye,Vector3.UP),center+eye).interpolate_with(Transform3D(Basis.looking_at(-work_eye,Vector3.UP),lift_focus+work_eye),blend)
	if reveal_water:
		if channel_age>=2.8 or g.pos.distance_to(HEAD)>8. or absf(g.speed)>1.8:
			reveal_water=false
		else:
			var pan:=smoothstep(0.,.78,channel_age)
			var crest:Vector3=axle.global_position+Vector3(-.67,1.07,.0)
			var upper_eye:=Vector3(1.4,1.04,-5.48)
			var upper:=Transform3D(Basis.looking_at(-upper_eye,Vector3.UP),crest+upper_eye)
			var eye:=Vector3(-4.7,9.1,-12.0)
			var end:=Transform3D(Basis.looking_at(-eye,Vector3.UP),wheel.global_position+Vector3(3.8,1.1,0)+eye)
			var pose:=gauge_view().interpolate_with(upper,pan).interpolate_with(end,smoothstep(.99,2.12,channel_age))
			g.cam.transform=g.cam.transform.interpolate_with(pose,1.-smoothstep(1.7,2.8,channel_age))
	if admire>0.:
		admire=maxf(0.,admire-dt)
		var eye:=Vector3(-5.6,4.6,-7.8)
		var target3:=cove.grotto.global_position+Vector3.UP*1.6
		var blend:=smoothstep(0.,.7,admire)*(1.-smoothstep(2.4,3.1,admire))
		g.cam.transform=g.cam.transform.interpolate_with(Transform3D(Basis.looking_at(-eye,Vector3.UP),target3+eye),blend)

	if picked and shower.wetness>.3 and note_time<=0. and g.pos.distance_to(cove.WELL)>6. and g.pos.distance_to(GARDEN)>6. and g.pos.distance_to(g.Map.LODGE)>6. and g.pos.distance_to(g.WIND_DOCK)>6.:g.port_caption.text="海雨替果筐降温 · 湿石缓转，出口看红白风袋"

	if active and not picked and night_stock and g.pos.distance_to(g.WIND_DOCK)<6. and note_time<=0.:
		g.port_caption.text="Q 随夜船把窑工订的果箱送去双灯窑　·　捎货 +6 枚"

	# Set the gauge instructions in the same legible face as other action prompts.
	if gauge_caption!=testing:
		gauge_caption=testing
		route_card.dress(g.title,"action" if testing else "title")
	# During handwork only the current input stays in the upper margin.
	if testing or transfer>0. or inspection>0. or reveal_water or ceremony>0.:
		g.info.hide();g.controls.hide();g.port_caption.hide()
		g.title.visible=testing or (inspection>0. and transfer<=0. and step==2)
		if testing:
			g.title.text="D　开闸，水还没到绿纹" if pressure<.46 else ("A　收闸，水漫进旁渠了" if pressure>.72 else "松开闸杆，等三盏铜灯亮齐")
		elif g.title.visible:g.title.text="E　接手闸杆"
	elif reading_well:
		g.info.hide();g.controls.hide();g.title.hide()
	elif relay_receipt>0 and note_time>0.:
		g.info.text="船运鲜果　+%d 枚"%relay_receipt;g.info.show()

func night_depart()->bool:
	if not night_stock or picked or owner_game.pos.distance_to(owner_game.WIND_DOCK)>6. or absf(owner_game.speed)>1.6:return false
	leave();owner_game.open_tide_dock(true,true);return true

func kiln_signed()->void:
	if not night_stock:return
	night_stock=false;night_sales+=1;income+=6
	owner_game.wind_wallet+=6;owner_game.file_postmarks()


func _exit_tree()->void:
	for source:AudioStreamPlayer3D in [river_sound,spill_sound,speaker,paddle_sound]:
		if is_instance_valid(source):
			source.stop()
			source.stream=null