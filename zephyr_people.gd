extends RefCounted
const Art=preload("res://workshop.gd")
const Bay=preload("res://tide_art.gd")
var a:=Art.new()
var b:=Bay.new()
var miller_gaze:=preload("res://workplace_gaze.gd").new()
var baker_gaze:=preload("res://workplace_gaze.gd").new()
var oven:Node3D
var embers:Array[MeshInstance3D]=[]
var goods:=preload("res://zephyr_bakery_goods.gd").new()
var bread_tray:Node3D
var baker:Node3D
var dough:Node3D
var blower:Node3D
var lamp:OmniLight3D
var breath_valve:=preload("res://zephyr_breath_valve.gd").new()
var intake:Node3D
var baker_features:=preload("res://zephyr_counter_faces.gd").new()
var miller_features:=preload("res://zephyr_counter_faces.gd").new()
var shift:=preload("res://zephyr_mill_shift.gd").new()

var flock:Array[Node3D]=[]
var apron_sign:Label3D
var bakery_awn:Node3D
var fog:MeshInstance3D
var mill_stones:Array[Node3D]=[]
var valve:Node3D
var grip:Node3D
const VALVE_AT:=Vector3(-5.54,.49,.43)
const PALM:=Vector3(0.,-.435,.038)
var seal:Node3D
var rope:MeshInstance3D
var grain:Node3D
var peel:Node3D
var peel_loaf:Node3D
var fire:ShaderMaterial
var bakery_window:OmniLight3D

func costume(actor:Node3D,role:String)->void:
	# The brim, feathers and delivery satchel belong to the messenger's uniform.
	for pigment in ["head_E7D8B9","head_E4A647","head_BC5849","head_B95747","body_A76C47","body_C29564"]:
		var remnant:=actor.find_child(pigment,true,false) as MeshInstance3D
		if remnant:remnant.hide()
	var colors:Dictionary
	if role=="miller":colors={"267A73":"#6f7688","21454C":"#573f40","B95747":"#916442","BC5849":"#987355","E7D8B9":"#dfcbae"}
	elif role=="baker":colors={"267A73":"#8c5b44","B95747":"#ddd2ae","BC5849":"#d3c7a5","21454C":"#69513e"}
	else:colors={"267A73":"#71856e","B95747":"#9eaa87","BC5849":"#8a9b7b","21454C":"#655c4c"}
	for part:MeshInstance3D in actor.find_children("*","MeshInstance3D",true,false):
		var key:=String(part.name).trim_prefix("body_").trim_prefix("head_")
		if colors.has(key):part.material_override=preload("res://work_cloth.gd").linen(colors[key])
	var hat:=a.group(actor,Vector3(0,1.73,-.016))
	preload("res://trade_attire.gd").dress(actor,hat,role)
func loaf(p:Node3D,v:Vector3)->Node3D:
	return goods.loaf(p,v)
func build(land,mill:Node3D,breadhouse:Node3D)->void:
	costume(land.miller,"miller");costume(land.apprentice,"miller");costume(land.coastal.priest,"priest")
	var detail=land.workshop_art
	oven=a.group(breadhouse,Vector3(-2.51,0,-2.03))
	var vault:=a.group(oven)
	var plinth:=detail.block(vault,Vector3(.60,.44,0),Vector3(1.84,.88,1.92),"#9b7864",0) as MeshInstance3D
	plinth.material_override=preload("res://quarry_stone.gd").blocks("#99765c","#645243")
	for wall_z in [-.77,.77]:
		detail.block(vault,Vector3(.63,1.08,wall_z),Vector3(1.60,.49,.39),"#8e5d42",0)
	detail.block(vault,Vector3(1.39,1.38,0),Vector3(.19,1.12,1.71),"#5d4436",0)
	detail.block(vault,Vector3(.53,.93,0),Vector3(1.45,.14,1.37),"#735341",0)
	detail.arch(vault,Vector3(-.23,1.28,0),.63,.99,1.67,13,"#a56d4d")
	detail.arch(vault,Vector3(-.33,1.28,0),.61,.84,.21,13,"#bb8f68")
	detail.block(vault,Vector3(-.35,.94,0),Vector3(.52,.13,1.72),"#aa8768",0)
	# The dark oven has real depth. Flames occupy the back half, while split
	# logs and three loaves catch the sidelight in the foreground.
	for j in 4:
		var stick:=a.beam(vault,Vector3(.16,1.02,-.50+j*.29),Vector3(.87,1.06,-.47+j*.29),.078,"#58382c")
		var coal:=a.cyl(oven,Vector3(.12,1.025,-.50+j*.29),.058,.07,.045,"#cd6538",9)
		coal.rotation.z=PI*.5;coal.material_override=b.glow("#d57837");embers.append(coal)
	for j in 3:
		loaf(vault,Vector3(.44,1.04,-.39+j*.40)).scale=Vector3.ONE*.54
	land.craft.batch(vault)
	fire=ShaderMaterial.new();fire.shader=preload("res://zephyr_hearth.gdshader")
	var fire_mesh:=QuadMesh.new();fire_mesh.size=Vector2(1.31,.79)
	var fire_face:=MeshInstance3D.new();fire_face.mesh=fire_mesh;fire_face.material_override=fire
	fire_face.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	oven.add_child(fire_face);fire_face.position=Vector3(.66,1.35,0);fire_face.rotation.y=-PI*.5
	lamp=OmniLight3D.new();oven.add_child(lamp);lamp.position=Vector3(.30,1.32,0);lamp.light_color=Color("#ffa257");lamp.omni_range=4.8
	bakery_window=OmniLight3D.new();oven.add_child(bakery_window);bakery_window.position=Vector3(1.28,1.98,.98)
	bakery_window.light_color=Color("#ffb168");bakery_window.omni_range=3.9
	bakery_awn=a.group(breadhouse,Vector3(-2.32,3.15,.21))
	make_canvas(bakery_awn)
	bread_tray=a.group(breadhouse,Vector3(-2.29,1.44,1.02))
	for j in 6:
		var piece:=loaf(bread_tray,Vector3((j%2)*.34,0,(j/2-1)*.52))
		piece.rotation.y=-.66+j*.21;piece.scale=Vector3.ONE*.81
	baker=a.courier(breadhouse);costume(baker,"baker")
	dough=a.group(baker)
	peel=a.group(dough)
	a.beam(peel,Vector3(0,0,-.44),Vector3(0,0,.58),.044,"#916947")
	a.ball(peel,Vector3(0,0,.76),Vector3(.52,.075,.58),"#a77b51",true)
	peel_loaf=loaf(peel,Vector3(0,.03,.77))
	peel_loaf.scale=Vector3.ONE*.87
	intake=a.group(mill,Vector3(-4.69,.0,1.57))
	var brass:=a.cyl(intake,Vector3.UP*.63,.51,.38,1.25,"#9d7d54",14);brass.material_override=preload("res://harbour_materials.gd").sample(2,"#b48f55",1.1,false,.6)
	for j in 8:
		var stud:=a.ball(intake,Vector3(.42*cos(j*TAU/8),.97,.42*sin(j*TAU/8)),Vector3.ONE*.11,"#dbb981",true)
	breath_valve.build(mill,intake)
	for j in 2:
		var wheel:=a.group(mill,Vector3(-3.88,1.26+j*1.16,2.04))
		var disk:=a.cyl(wheel,Vector3.ZERO,.63-j*.10,.63-j*.10,.23,"#968768",14);disk.rotation.z=PI/2
		for k in 9:
			var ph:=k*TAU/9
			a.box(wheel,Vector3(-.128,.41*cos(ph),.41*sin(ph)),Vector3(.09,.095,.15),"#c0a97a").rotation.x=-ph
		mill_stones.append(wheel)
	# The lever sits at the hose inlet. Its horizontal crossbar is gripped on the near end.
	var neck:=a.cyl(mill,VALVE_AT,.19,.15,.43,"#476461",16)
	neck.position.y-=.10
	valve=a.group(mill,VALVE_AT)
	a.cyl(valve,Vector3.ZERO,.19,.19,.25,"#b58c50",16).rotation.z=PI*.5
	a.beam(valve,Vector3.ZERO,Vector3.UP*.63,.063,"#aa7654")
	grip=a.group(valve,Vector3(-.18,.64,0.))
	a.beam(valve,Vector3(.11,.64,0.),Vector3(-.29,.64,0.),.077,"#574132")
	var frame:=a.group(mill,Vector3(-4.75,0,-1.60))
	grain=land.flour(frame,Vector3(-.61,.14,.94))
	var stamp:=a.group(grain,Vector3(-.42,.54,-.105));stamp.rotation.y=-1.83
	var patch:=a.ball(stamp,Vector3.ZERO,Vector3(.38,.38,.052),"#5d7a70")
	patch.material_override=preload("res://work_cloth.gd").linen("#54776d")
	for k in 3:
		var stalk:=a.ball(stamp,Vector3((k-1)*.065,.025,.032),Vector3(.043,.203-.035*absf(k-1),.025),"#d9c194")
		stalk.rotation.z=(1-k)*.37
	for h in [.225,.78]:
		var hoop:=a.ring(grain,Vector3(0,h,0),.405,.025,"#967a51")
		hoop.scale=Vector3(1.,1.,.93)
	for side in [-1.,1.]:
		a.beam(grain,Vector3(side*.34,.20,.04),Vector3(side*.39,.64,.06),.035,"#785938")
		a.beam(grain,Vector3(side*.39,.64,.06),Vector3(0,1.18,0),.035,"#785938")
	rope=a.cyl(frame,Vector3.ZERO,.035,.035,1.0,"#a38964",8)
	var sheave:=a.cyl(frame,Vector3(-.61,3.48,.94),.21,.21,.15,"#9b794a",18)
	sheave.rotation.z=PI*.5
	a.beam(frame,Vector3(-.61,3.48,.73),Vector3(-.08,1.56,-.29),.035,"#98714c")
	for i in 8:
		var dust:=a.ball(mill,Vector3.ZERO,Vector3.ONE*.14,"#eadfc3",true);flock.append(dust)
	miller_gaze.fit(land.miller)
	baker_gaze.fit(baker)
	baker_features.fit(baker,"baker")
	miller_features.fit(land.miller,"miller")
	shift.make_workplace(land,self)

func tick(land,t:float,level:float,elapsed:float,transferring:bool)->void:
	breath_valve.tick(land.feed_age,land.target_result,land.bakery_vacant)
	var open:=smoothstep(1.13,1.96,level)
	var pull:=smoothstep(.22,.98,land.feed_age) if land.target_result>0. else 0.
	valve.rotation.x=lerpf(-.56,.57,pull)
	var release:=smoothstep(1.39,2.03,land.feed_age) if land.target_result>0. else 0.
	var worker:Node3D=land.miller
	worker.rotation.y=PI
	worker.position=Vector3(-5.34,.04,VALVE_AT.z+.39+sin(valve.rotation.x)*.64)
	worker.position.z+=release*.26
	var arm:=worker.get_node("ArmR") as Node3D
	var target:=worker.to_local(grip.global_position)-arm.position
	var grab:=Basis(Quaternion(PALM.normalized(),target.normalized()))
	arm.basis=grab.slerp(Basis(Vector3.RIGHT,-.19),release)
	worker.get_node("ArmL").rotation.x=-.32-.69*sin(pull*PI)
	# The baker inserts the peel, draws a hot loaf, then turns to the counter.
	# The loading and serving points stay in world space as her weight changes.
	var beat:=fmod(maxf(0.,land.feed_age-1.13),5.8)
	var insert:=smoothstep(.15,.95,beat)*(1.-smoothstep(1.08,1.79,beat))
	var serve:=smoothstep(1.12,2.00,beat)*(1.-smoothstep(3.48,5.18,beat))
	var step_phase:=sin(serve*PI*3.)*sin(serve*PI)
	baker.position=Vector3(-3.18-.35*open+insert*.16,.045+.039*absf(step_phase),-.98-.18*insert+serve*.56)
	baker.rotation.y=lerp_angle(-.82,lerp_angle(2.32,-.65,serve),open)
	baker.rotation.z=-.043*insert
	baker.get_node("LegL").rotation.x=step_phase*.39;baker.get_node("LegR").rotation.x=-step_phase*.39
	baker.get_node("ArmL").rotation.x=-.37-open*(.55+.29*insert)
	baker.get_node("ArmR").rotation.x=-.45-open*(.52+.31*insert)
	dough.visible=open>.31;bread_tray.visible=open>.52
	peel.position=Vector3(.018,1.10-.12*serve,.49+.37*insert)
	peel.rotation.x=-.12*serve+.045*insert
	peel_loaf.visible=beat>1.04 and beat<2.80
	bakery_awn.scale.x=.15+open*.85
	for j in embers.size():embers[j].visible=open>.12
	fire.set_shader_parameter("heat",open)
	lamp.visible=open>.06;lamp.light_energy=open*(1.58+.14*sin(t*5.4)+.06*sin(t*8.1))
	bakery_window.visible=lamp.visible;bakery_window.light_energy=open*.62
	for i in mill_stones.size():mill_stones[i].rotation.x=land.mill_angle*1.76*smoothstep(1.03,1.29,level)
	var lifting:=smoothstep(.94,2.58,land.feed_age)
	var arrest:=maxf(0.,land.feed_age-2.55)
	grain.position.y=.15+minf(level,1.)*(1.53*lifting+.068*sin(arrest*13.)*exp(-3.7*arrest))
	grain.position.z=.94+minf(level,1.)*sin(land.feed_age*6.)*sin(lifting*PI)*.13
	grain.rotation.x=.057*sin(lifting*TAU)*minf(level,1.)
	grain.scale=Vector3(1.-.055*sin(PI*lifting),1.+.035*sin(PI*lifting),1.-.055*sin(PI*lifting))
	var end:=grain.position+Vector3.UP*1.18;var start:=Vector3(-.61,3.54,.94)
	rope.position=(start+end)*.5;rope.scale.y=start.distance_to(end);rope.quaternion=Quaternion(Vector3.UP,(start-end).normalized())
	for i in flock.size():
		var u:=fposmod(t*.64+i*.147,1.)
		flock[i].visible=open>.5;flock[i].position=Vector3(-4.05-.72*u,1.5+u*.6,2.1+sin(i*.84+u*4)*.25);flock[i].scale=Vector3.ONE*(.035+.13*sin(u*PI))

	shift.mill_shift(land,self,t,level)
	shift.bakers_work(land,self,open)
	var loaded:=smoothstep(.92,1.8,land.feed_age) if land.target_result>0. else 0.
	miller_gaze.watch(grip.global_position.lerp(grain.global_position,loaded),t,.9)
	if open>.20:
		baker_gaze.watch(peel_loaf.global_position.lerp(land.festival.first_loaf.global_position,.25),t,.86)

func make_canvas(p:Node3D)->void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 11:
		for j in 28:
			for ij:Vector2i in [Vector2i(i,j),Vector2i(i+1,j),Vector2i(i+1,j+1),Vector2i(i,j),Vector2i(i+1,j+1),Vector2i(i,j+1)]:
				var u:=ij.x/11.
				var v:=ij.y/28.
				var hem:=smoothstep(.86,1.,u)
				var reach:=minf(u/.90,1.)
				var y:=-.18*reach-.10*sin(PI*reach)-hem*(.18+.08*cos(v*PI*16.))
				st.set_uv(Vector2(u,v))
				st.set_normal(Vector3(-.24,.97,0).lerp(Vector3.LEFT,hem))
				st.add_vertex(Vector3(-1.34*reach,y,(v-.5)*4.28))
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://zephyr_bake_canvas.gdshader")
	mat.set_shader_parameter("weave",preload("res://art/kiln_linen.png"))
	var canvas:=MeshInstance3D.new();canvas.mesh=st.commit();canvas.material_override=mat;p.add_child(canvas)
	for side in [-1.,1.]:
		a.beam(p,Vector3(0,-.69,side*2.06),Vector3(-1.33,-.17,side*2.06),.045,"#8c6a4d")
	a.beam(p,Vector3(-1.33,-.18,-2.17),Vector3(-1.33,-.18,2.17),.046,"#997b59")
