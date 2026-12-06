extends Node3D

const TILE:=preload("res://art/spring_arethusa.jpg")
const WELL:=Vector2(85,35)
var a:=preload("res://workshop.gd").new()
var coastal:=preload("res://coastal_craft.gd").new()
var architecture:=preload("res://tide_art.gd").new()
var grotto_pour:=preload("res://ewer_stream.gd").new()
var fins:Array[Node3D]=[]
const RunningWater:=preload("res://spring_runwater.gd")
var spray_drops:Array[MeshInstance3D]=[]
var gauge_water:MeshInstance3D
var waterline:MeshInstance3D
var float_marker:Node3D
var float_rod:Node3D
var sluice:Node3D
var relief:=preload("res://spring_relief.gd").new()
var spill:Node3D
var stream:Node3D
var gauge:Node3D
var gauge_inlays:Array[MeshInstance3D]=[]
var ribbon:Node3D
var goddess:Node3D
var grotto:Node3D
var tiles:Array[Node3D]=[]

func tile(parent:Node3D,at:Vector3,wide:float,yaw:float)->void:
	var base:=a.group(parent,at);base.rotation.y=yaw
	a.box(base,Vector3.ZERO,Vector3(wide+.13,wide+.13,.15),"#c4a571")
	var picture:=Sprite3D.new();base.add_child(picture);picture.texture=TILE
	picture.pixel_size=wide/TILE.get_width();picture.position.z=.084
	picture.shaded=true;picture.modulate=Color("#d6c7af")
	tiles.append(base)

func label(parent:Node3D,at:Vector3,words:String)->Label3D:
	var l:=Label3D.new();parent.add_child(l);l.position=at;l.text=words
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED;l.font=preload("res://harbour_fonts.gd").body()
	l.pixel_size=.009;l.font_size=29;l.outline_size=6;l.modulate=Color("#ffe3af");return l

func setup(g,head:Node3D)->void:
	var land=g.land
	grotto=a.group(self,land.surface(WELL+Vector2(0,5.1)))
	for i in 4:
		var shelf:=Vector3(-14.+i*8.8,.3,10.8+sin(i*1.5)*3.1)
		coastal.outcrop(grotto,shelf,Vector3(11.8,8.4+(i%2)*3.,8.2),33+i)
		a.cypress(grotto,shelf+Vector3(.3,3.45,0),1.38)
		if i==2:coastal.villa(grotto,shelf+Vector3(0,3.36,.4),4.4,2.6,-.68,0)
	for j in 8:
		var ang:=.25+j*.37
		var x:=cos(ang)*6.35
		var z:=sin(ang)*2.6
		coastal.crag(grotto,Vector3(x,-.8,z),Vector3(2.9,4.6+j%3*.6,2.7),j+2)
	for j in 5:
		var arch:=architecture.arch(grotto,Vector3((j-2)*2.1,0,1.45),.88,1.64,.88,0.,grotto.global_position.y+.15)
		a.box(arch,Vector3(0,2.8,0),Vector3(2.13,.21,1.06),"#d3b395")
	for side in [-1,1]:
		a.cypress(grotto,Vector3(side*5.1,.08,-.3),1.45)
		coastal.plant(grotto,Vector3(side*3.1,.10,-1.30),3+side,true)
	var pool:=a.cyl(grotto,Vector3(0,.12,-.62),2.9,2.95,.29,"#beaa8b",36)
	pool.scale.z=.59
	var w:=a.cyl(pool,Vector3.UP*.19,2.73,2.73,.08,"#64bbae",36)
	a.ring(pool,Vector3.UP*.19,2.81,.082,"#d9bea0")
	goddess=a.group(grotto,Vector3(0,.30,.66))
	a.cyl(goddess,Vector3.UP*.37,.64,.48,.74,"#d8c5a7",16)
	var fountain:=a.group(goddess,Vector3(0,.34,0))
	fountain.rotation.y=PI
	fountain.scale=Vector3.ONE*1.20
	var likeness:=preload("res://spring_eye.gd").new().build(a,fountain)
	var mouth:=likeness.get_node("Ewer/Mouth") as Node3D
	grotto.add_child(grotto_pour)
	grotto_pour.connect_ends(mouth.global_position,grotto.to_global(Vector3(-.73,.35,-.83)))
	tile(grotto,Vector3(0,3.70,1.49),1.5,PI)
	label(grotto,Vector3(.35,2.91,-.45),"阿瑞图萨泉眼")
	for j in 5:
		var fish:=a.group(pool);fins.append(fish)
		a.ball(fish,Vector3.ZERO,Vector3(.30,.085,.12),"#d7b06c",true)
		a.ball(fish,Vector3(-.18,.01,0),Vector3(.16,.12,.045),"#c59155",true)
	for k in 19:
		var x:=54.+k*3.84
		var off:float=land.cove_path(x)+(-4.45 if k%2 else 4.62)
		if x>101. and (land.canal_lane_distance(Vector2(x,off))<4.5 or Vector2(x,off).distance_to(land.CANAL_PARK)<12.):continue
		var at:Vector3=land.surface(Vector2(x,off))
		a.prop(self,"garden/grass_large",at,.49+(k%3)*.08,k*.93)
		if k%4==1:olive(at,k)
	for x in range(54,126,9):
		var z:float=land.cove_path(x)+3.47
		if x>101. and land.canal_lane_distance(Vector2(x,z))<4.5:continue
		var p:Vector3=land.surface(Vector2(x,z))
		coastal.plant(self,p,3+x%4,x%2==0)
		a.cyl(self,p+Vector3.UP*.44,.14,.105,.88,"#cdaf85")
	for x in [55.,105.]:
		var p:Vector3=land.surface(Vector2(x,land.cove_path(x)+3.15))
		a.column(self,p,2.12);tile(self,p+Vector3.UP*2.35,.90,PI/2 if x>85 else -PI/2)
	var pilaster:=a.box(head,Vector3(3.40,1.84,-.38),Vector3(1.73,3.28,.54),"#b9a284")
	pilaster.material_override=preload("res://quarry_stone.gd").blocks("#bba78a","#827766")
	a.box(head,Vector3(3.40,3.59,-.46),Vector3(1.95,.18,.85),"#ccb899")
	a.box(head,Vector3(3.40,.40,-.44),Vector3(1.94,.35,.82),"#aa9276")
	tile(head,Vector3(3.40,2.48,-.72),1.43,PI)
	make_gauge(head)

func olive(at:Vector3,seed_index:int)->void:
	var tree:=preload("res://lodge_olive.gd").make(seed_index*61,false)
	add_child(tree)
	tree.position=at
	tree.rotation.y=seed_index*1.7
	tree.scale=Vector3.ONE*(1.04+.07*(seed_index%4))

var splash_stones:Array[MeshInstance3D]=[]
var last_wash:=-1

func glaze(tint:String, metallic:float)->ShaderMaterial:
	var m:=ShaderMaterial.new()
	m.shader=preload("res://spring_fittings.gdshader")
	m.set_shader_parameter("tint",Color(tint))
	m.set_shader_parameter("metal",metallic)
	return m

func make_gauge(head:Node3D)->void:
	gauge=a.group(head,Vector3(-3.35,.14,-1.16))
	var casing:=a.box(gauge,Vector3.UP*1.33,Vector3(1.55,2.60,.49),"#a58b68")
	casing.material_override=preload("res://quarry_stone.gd").blocks("#bca483","#877662",false)
	splash_stones.append(casing)
	for side in [-1.,1.]:
		a.box(gauge,Vector3(side*.62,1.37,-.265),Vector3(.048,2.34,.085),"#c3a377")
		for height in [.28,2.46]:
			a.ball(gauge,Vector3(side*.63,height,-.31),Vector3(.099,.099,.052),"#d6b57d",true)
	var enamel:=glaze("#315e61",.23)
	var bronze:=glaze("#b19062",.68)
	var back:=a.box(gauge,Vector3(0,1.39,-.28),Vector3(.98,2.1,.085),"#354f52")
	back.material_override=enamel
	var band:=a.box(gauge,Vector3(0,1.672,-.35),Vector3(.95,.525,.08),"#689d81")
	band.material_override=glaze("#779c76",.17)
	for y:float in [1.409,1.935]:
		a.box(gauge,Vector3(0,y,-.395),Vector3(.95,.019,.024),"#baae7e")
	var lintel:=a.box(gauge,Vector3(0,2.67,-.19),Vector3(1.60,.33,.30),"#907857")
	lintel.material_override=preload("res://harbour_materials.gd").sample(1,"#9e7b50",1.4,false,.48)
	for i in 3:
		var recess:=Vector3(.39-i*.39,2.69,-.35)
		var bezel:=a.ring(gauge,recess,.117,.026,"#ba9961")
		bezel.rotation.x=PI*.5
		bezel.material_override=bronze
		a.ball(gauge,recess,Vector3(.22,.22,.10),"#695e49",true)
		gauge_inlays.append(a.ball(gauge,recess-Vector3(0,0,.06),Vector3(.17,.17,.065),"#b4e4bf",true))
	var scale_plate:=a.box(gauge,Vector3(.356,1.39,-.412),Vector3(.245,2.04,.034),"#4a6663")
	scale_plate.material_override=glaze("#63716a",.32)
	var scale_ink:=glaze("#e4d7ae",.16)
	for i in 9:
		var length:=.219 if i%2==0 else .123
		var mark:=a.box(gauge,Vector3(.459-length*.5,.43+i*.24,-.434),Vector3(length,.025,.026),"#ccc7a1")
		mark.material_override=scale_ink
	# The float now rests on a visible column fed by the valve.
	gauge_water=a.box(gauge,Vector3(-.14,.40,-.408),Vector3(.41,.04,.075),"#338d85")
	var lens:=ShaderMaterial.new()
	lens.shader=preload("res://spring_sight_glass.gdshader")
	gauge_water.material_override=lens
	waterline=a.box(gauge,Vector3(-.14,.43,-.46),Vector3(.43,.032,.082),"#bbecda")
	for x in [-.37,.09]:
		a.box(gauge,Vector3(x,1.39,-.405),Vector3(.027,2.06,.089),"#9b8367")
	float_rod=a.group(gauge,Vector3(0,0,-.48))
	var spindle:=a.cyl(float_rod,Vector3.UP*.68,.021,.021,.77,"#b8a27a")
	spindle.material_override=bronze
	float_marker=a.group(float_rod,Vector3.UP*.72)
	var float_bottom:=a.cyl(float_marker,Vector3.DOWN*.068,.063,.16,.138,"#b17847",12)
	var float_top:=a.cyl(float_marker,Vector3.UP*.061,.16,.075,.129,"#ca9956",12)
	float_bottom.material_override=glaze("#ab7749",.53)
	float_top.material_override=glaze("#d5ab63",.6)
	a.ring(float_marker,Vector3.ZERO,.161,.013,"#e0bf7c")
	var needle:=a.group(float_marker,Vector3(.17,0,-.018))
	a.box(needle,Vector3(.064,0,0),Vector3(.175,.045,.047),"#d4b16b")
	a.ball(needle,Vector3(.144,0,0),Vector3(.057,.069,.051),"#e3cc8a",true)
	relief.build(a,gauge,bronze)
	sluice=a.group(head,Vector3(.2,.13,-.76))
	for j in 5:a.box(sluice,Vector3(0,j*.24,0),Vector3(2.1,.21,.16),"#77694e")
	# A stone lip leads directly from the sluice over the wheel paddles.
	for nozzle:Vector3 in [Vector3(-1.09,4.27,-.84),Vector3(2.95,3.74,-1.17)]:
		a.box(head,nozzle,Vector3(.68,.13,1.05),"#9b8a66")
		for side in [-1.,1.]:
			a.box(head,nozzle+Vector3(.34*side,.12,0),Vector3(.10,.23,1.1),"#b9a075")
	stream=a.group(head,Vector3(-1.09,4.30,-1.37))
	spill=a.group(head,Vector3(2.95,3.79,-1.71))
	for outlet in [stream,spill]:
		RunningWater.sheet(outlet,.54 if outlet==stream else .72,2.92,.31,outlet==stream)
		for j in 5:
			spray_drops.append(a.ball(outlet,Vector3.ZERO,Vector3(.08,.066,.08),"#bfdfcf",true))
func tick(t:float,pressure:float,opening:float,step:int,testing:bool,steady:float=0.)->void:
	float_marker.set_meta(&"steady_fraction",clampf(steady,0.,1.))
	for i in gauge_inlays.size():
		gauge_inlays[i].visible=step>=3 or (testing and steady>=(i+1)/3.)
		var wake:=1.+.11*sin(t*6.-i*1.3) if testing else 1.
		gauge_inlays[i].scale=Vector3(.17,.17,.065)*wake
	for j in fins.size():
		var ang:=t*.32+j*1.3
		fins[j].position=Vector3(sin(ang)*1.8,.25,cos(ang)*1.52)
		fins[j].rotation.y=ang
	var level:=clampf(pressure,0.,1.) if testing else (.59 if step>=3 else 0.)
	var wash_band:=roundi(level*8.)
	if wash_band!=last_wash:
		last_wash=wash_band
		for stone in splash_stones:
			preload("res://quarry_stone.gd").set_waterline(stone,gauge.global_position.y-.48+.16*wash_band)
	float_rod.position.y=level*2.02-.24
	var surface_y:=float_rod.position.y+.72
	gauge_water.visible=testing or step>=3
	waterline.visible=gauge_water.visible
	gauge_water.scale.y=maxf(.025,surface_y-.37)
	gauge_water.position.y=.37+gauge_water.scale.y*.5
	waterline.position.y=surface_y
	sluice.position.y=.13+(opening*1.08 if testing else (1.18 if step>=3 else 0.))
	spill.visible=testing and pressure>.72
	relief.show_flow(t,maxf(0.,pressure-.72) if testing else 0.)
	stream.visible=(testing and pressure>.06) or step>=3
	stream.scale.x=.85 if step>=3 else clampf(pressure,.16,1.)
	for i in spray_drops.size():
		var phase:=fposmod(t*2.4+i*.20,1.)
		var hit:=-.32 if i<5 else 0.
		spray_drops[i].position=Vector3(hit+(i%5-2)*phase*.23,-2.90+.57*sin(PI*phase)-.27*phase,-.31-.47*phase)