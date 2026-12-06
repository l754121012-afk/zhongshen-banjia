extends Node3D

const Art=preload("res://workshop.gd")
const Night=preload("res://night_art.gd")
var art:=Art.new()
var night:=Night.new()
var face:=preload("res://harbour_fonts.gd").body()
var lights:Array[Node3D]=[]
var patrons:Array[Node3D]=[]
var mill_hand:Node3D
var hand_sack:Node3D
var sack_rows:Array[Node3D]=[]
var grain_stack:Node3D
var feast:Node3D
func set_feast(play_music:=false)->void:
	if not is_instance_valid(feast):
		feast=preload("res://quay_feast.gd").new();add_child(feast);feast.position=Vector3(6.1,.02,0)
	if play_music:feast.unveil()
var sheaf:Node3D
var stars:Array[Node3D]=[]
var oven_installed:=true
var kettle:Node3D
const END_OF_SHIFT:=8.6
var stair_worker:Node3D
var apprentice:Node3D
var worker_face:=preload("res://speaker_pose.gd").new()
var apprentice_face:=preload("res://speaker_pose.gd").new()
var lunch_pail:Node3D
var pail_cloth:Node3D
var supper_roll:Node3D

var light_sources:Array[OmniLight3D]=[]
var wick_glows:Array[MeshInstance3D]=[]
var worker_grip:Node3D
var apprentice_grip:Node3D
var local_worker:Node3D
var keeper:Node3D
var handlight:Node3D
var keeper_taper:MeshInstance3D
var baker_taper:MeshInstance3D
var reflections:Array[Node3D]=[]
var night_water:ShaderMaterial

func bind_shore_lights(water:ShaderMaterial,kiln:Node3D)->void:
	night_water=water
	var a:=kiln.to_global(Vector3(.08,0.,-2.45))
	var b:=kiln.to_global(Vector3(.08,0.,2.45))
	var edge:=to_global(Vector3(-.28,0.,-1.65))
	water.set_shader_parameter("kiln_edge",Vector4(a.x,a.z,b.x,b.z))
	water.set_shader_parameter("quay_edge",Vector2(edge.x,edge.z))
	water.set_shader_parameter("shore_lights",true)
	for strip in reflections:
		for ripple in strip.get_children():ripple.hide()
	reflect_wicks()

func reflect_wicks()->void:
	night_water.set_shader_parameter("quay_wicks",Vector3(light_sources[0].light_energy,light_sources[1].light_energy,light_sources[2].light_energy)/1.80)
var windows:Array[Node3D]=[]
var wooden_sign:Node3D
var awning:Node3D
var sailcloth:=ShaderMaterial.new()
var cloth_roll:MeshInstance3D
var marquee:Node3D
var baker:Node3D
var torch:Node3D
var signboard:Label3D
var plaque:Label3D
var lampholder:Node3D

func lantern(parent:Node3D,at:Vector3)->Node3D:
	return preload("res://votive_lamp.gd").build(parent,at,art)

func waterfront()->void:
	var craft:=preload("res://coastal_craft.gd").new()
	# A stepped breakwater joins the market to the houses above the tidal quay.
	var wall=art.box(self,Vector3(0,-.67,7.2),Vector3(22,2.35,9.4),"#9b8772")
	var limestone:=ShaderMaterial.new()
	limestone.shader=preload("res://night_wharf.gdshader")
	limestone.set_shader_parameter("atlas",preload("res://art/harbour_materials.png"))
	wall.material_override=limestone
	for i in 19:
		var coping=art.box(self,Vector3((i-9)*1.14,.41,2.6),Vector3(1.11,.40,1.03),"#b5a081")
		coping.material_override=preload("res://harbour_materials.gd").sample(0,"#b5a081",3.12,true,.78)
	for i in 3:
		var x:float=(i-1)*6.8
		craft.villa(self,Vector3(x,.5,7.5+i%2),5.55,3.35+i%2*.9,PI,1+i%2)
		for side in [-1,1]:
			var glow:=art.box(self,Vector3(x+side*1.7205,.5+(3.35+i%2*.9)*.69,5.45+i%2),Vector3(.50,.78,.045),"#e8b473")
			glow.material_override=night.emission("#edb66a",.65);windows.append(glow)
	for j in [-1,1]:
		art.beam(self,Vector3(j*4.2,.48,3.98),Vector3(j*4.2,4.68,3.98),.075,"#786342")
	for x in [-8.8,8.2]:
		art.cypress(self,Vector3(x,.53,5.1),1.42)
	marquee=art.group(self,Vector3(0,.52,3.98))
	for j in 9:
		var x:float=(j-4)*.94
		var y:=3.36+.036*x*x
		art.beam(marquee,Vector3(x-.48,y+.02,0),Vector3(x+.48,y+.02,0),.025,"#655b45")
		night.glow(marquee,Vector3(x,y-.13,0),Vector3(.18,.28,.18),"#ffcc80",1.3)
func grain_received()->void:
	if is_instance_valid(grain_stack):return
	grain_stack=art.group(self,Vector3(2.7,.20,-.89))
	for j in 6:
		var pos:=Vector3((j%3-1)*.62,(j/3)*.45+.20,0)
		sack_rows.append(art.ball(grain_stack,pos,Vector3(.70,.52,.66),"#c8b184",true))
		art.box(grain_stack,pos+Vector3.UP*.22,Vector3(.36,.06,.04),"#81684b")
	# A votive sheaf is hoisted at the waterfront when the first grain lands.
	sheaf=art.group(self,Vector3(3.43,2.40,.81))
	var disk:=art.cyl(sheaf,Vector3.ZERO,.54,.54,.12,"#35675f",32);disk.rotation.x=PI/2
	var reverse_edge:=art.ring(sheaf,Vector3(0,0,.09),.50,.038,"#d6ad65");reverse_edge.rotation.x=PI/2
	var edge:=art.ring(sheaf,Vector3(0,0,-.09),.50,.038,"#d6ad65");edge.rotation.x=PI/2
	for side in [-1.,0.,1.]:
		var stalk:=art.group(sheaf,Vector3(0,-.29,-.13));stalk.rotation.z=-side*.40
		art.beam(stalk,Vector3.ZERO,Vector3(0,.68,0),.024,"#d8b878")
		for j in 3:
			for sign_x in [-1.,1.]:
				var ear:=art.ball(stalk,Vector3(sign_x*.060,.31+j*.10,0),Vector3(.073,.15,.052),"#ead099",true)
				ear.rotation.z=-sign_x*.44
		var reverse:=stalk.duplicate() as Node3D
		sheaf.add_child(reverse);reverse.position.z=.13
	art.beam(self,Vector3(3.43,.24,.89),Vector3(3.43,3.14,.89),.061,"#97744c")
	for j in 15:
		var seed:=night.glow(self,Vector3.ZERO,Vector3(.066,.13,.055),"#f7ce77",1.25)
		stars.append(seed);seed.hide()
	var pallet:=art.box(grain_stack,Vector3(0,-.02,0),Vector3(2.25,.12,.94),"#806447")
func unload_from(t:float,barge:Node3D)->void:
	if grain_stack==null:grain_received()
	if mill_hand==null:
		mill_hand=art.courier(self);preload("res://zephyr_people.gd").new().costume(mill_hand,"miller")
		mill_hand.scale=Vector3.ONE*.88
		hand_sack=art.ball(mill_hand,Vector3(0,1.08,.47),Vector3(.78,.60,.61),"#c3aa7c",true)
	plaque.visible=t>5.65
	var lift:=smoothstep(2.1,4.75,t)
	sheaf.position.y=1.22+1.18*lift;sheaf.scale=Vector3.ONE*(.75+.25*lift)
	for j in stars.size():
		var f:=clampf((t-2.3-j*.062)/1.75,0.,1.)
		stars[j].visible=f>0. and f<1.
		if stars[j].visible:
			var ang:=j*2.40+f*1.28
			stars[j].position=sheaf.position+Vector3(cos(ang)*(.46+f*.46),-.54+f*2.00,sin(ang)*.54)
			stars[j].scale=Vector3(.085,.18,.065)*sin(f*PI)
	var phase:=clampf(t-1.0,0.,4.65)
	var u:=fmod(phase,1.55)/1.55
	var row:=mini(2,floori(phase/1.55))
	var from:=to_local(barge.hull.to_global(Vector3(-.4,.48,0)))
	var target:=Vector3(2.55,.18,-.55)
	var carrying:=u<.72
	mill_hand.position=from.lerp(target,smoothstep(0.,.71,u)) if carrying else target.lerp(from,smoothstep(.72,1.,u))
	mill_hand.rotation.y=atan2(target.x-from.x,target.z-from.z)+(0. if carrying else PI)
	mill_hand.position.y+=absf(sin(u*TAU*4.))*.065
	mill_hand.get_node("LegR").rotation.x=.42*sin(u*TAU*4.)
	mill_hand.get_node("LegL").rotation.x=-.42*sin(u*TAU*4.)
	mill_hand.get_node("ArmR").rotation.x=-.9 if carrying else -.20
	mill_hand.get_node("ArmL").rotation.x=-.9 if carrying else -.20
	hand_sack.visible=carrying and t>1.
	for j in sack_rows.size():sack_rows[j].visible=j<row*2+(2 if u>.66 else 0) or t>5.65
	for j in barge.sacks.size():barge.sacks[j].visible=j>=row*2+(2 if carrying else 0) and t<5.65
	if t>5.65:
		mill_hand.position=target;hand_sack.hide();mill_hand.rotation.y=-.7
		mill_hand.get_node("ArmR").rotation.x=-.18;mill_hand.get_node("ArmL").rotation.x=-.18
		mill_hand.get_node("LegR").rotation.x=0;mill_hand.get_node("LegL").rotation.x=0

func breakfast_stall(stock:bool)->void:
	var counter:=art.group(self,Vector3(-2.95,.17,.87))
	art.box(counter,Vector3.UP*.47,Vector3(1.62,.94,.61),"#88603f")
	art.box(counter,Vector3.UP*.97,Vector3(1.75,.11,.70),"#d1ae75")
	for i in (5 if stock else 2):
		preload("res://zephyr_people.gd").new().loaf(counter,Vector3((i%3-1)*.46,1.02,(i/3-.5)*.28)).scale=Vector3.ONE*.65
func build(lit:bool)->void:
	for i in 5:
		var tread:=art.box(self,Vector3(.1,.05+i*.075,1.5+i*.28),Vector3(3.3,.25,.38),"#b4a48e")
		tread.material_override=preload("res://harbour_materials.gd").sample(0,"#b4a48e",4.,true,.58)
		art.box(self,Vector3(.1,.174+i*.075,1.35+i*.28),Vector3(3.26,.016,.046),"#bba88d")
	if marquee==null:
		art.box(self,Vector3(.1,.31,3.30),Vector3(3.35,.41,1.14),"#aa977e")
	for i in 21:
		var tint:="#a58865" if i%3 else "#b0926f"
		var timber:=art.box(self,Vector3((i-10)*.41,.04,0),Vector3(.398,.25,3.2),tint)
		timber.material_override=preload("res://harbour_materials.gd").sample(1,tint,2.75,false,.79)
	for x in [-3.8,-1.,1.3,3.8]:
		art.cyl(self,Vector3(x,-.45,1.32),.14,.21,2.1,"#74614c")
	for z in [-1.27,1.27]:art.beam(self,Vector3(-4.25,-.18,z),Vector3(4.25,-.18,z),.13,"#705b47")
	awning=art.group(self,Vector3(-3.68,3.23,-.9))
	var canopy:=MeshInstance3D.new()
	var sheet:=PlaneMesh.new()
	sheet.size=Vector2(4.2,2.12);sheet.subdivide_width=26;sheet.subdivide_depth=13
	canopy.mesh=sheet
	sailcloth.shader=preload("res://port_suncloth.gdshader")
	sailcloth.set_shader_parameter("flax",Color("#bac4b4"))
	sailcloth.set_shader_parameter("madder",Color("#336b83"))
	sailcloth.set_shader_parameter("dye_strength",.94)
	sailcloth.set_shader_parameter("breeze",.30)
	canopy.material_override=sailcloth
	canopy.custom_aabb=AABB(Vector3(-2.19,-1.1,-.12),Vector3(4.38,1.6,2.2))
	awning.add_child(canopy);canopy.scale.x=3.2/4.2;canopy.position.x=1.60
	cloth_roll=art.beam(self,Vector3(-3.68,3.24,-.99),Vector3(-3.68,2.78,.91),.065,"#41798a")
	art.beam(self,Vector3(-3.52,0,-.76),Vector3(-3.52,3.28,-.76),.075,"#785a3e")
	art.beam(self,Vector3(-.62,0,.78),Vector3(-.62,2.79,.78),.075,"#785a3e")
	kettle=art.group(self,Vector3(-2.95,.18,-.3))
	if oven_installed:
		var oven:=preload("res://hearth_art.gd").new();oven.build(kettle);oven.glow(80,0)
	else:
		art.cyl(kettle,Vector3.UP*.36,.28,.42,.72,"#915a3f",12)
		art.ring(kettle,Vector3.UP*.72,.36,.06,"#ca9558")
		night.glow(kettle,Vector3.UP*.76,Vector3(.53,.23,.53),"#ea964c",.8)
	baker=art.courier(self);preload("res://zephyr_people.gd").new().costume(baker,"baker")
	baker_taper=art.cyl(baker,Vector3.ZERO,.029,.022,1.,"#9a7953",8)
	torch=night.glow(baker,Vector3(.46,1.25,.35),Vector3(.14,.35,.14),"#ffad50",1.4)
	keeper=art.courier(self)
	preload("res://bell_household.gd").new().dress(keeper,true)
	keeper_taper=art.cyl(keeper,Vector3.ZERO,.028,.022,1.,"#a5865e",8)
	handlight=night.glow(keeper,Vector3(-.41,1.26,.23),Vector3(.13,.32,.13),"#efb259",1.3)
	for i in 3:
		var here:=Vector3(-.28+i*1.60,.18,.1)
		art.cyl(self,here+Vector3.UP*.49,.24,.35,.99,"#c4a885",10)
		var lamp:=lantern(self,here+Vector3.UP*.98)
		if i==0:lampholder=lamp
		var flame:=art.group(self,here+Vector3.UP*1.78)
		night.glow(flame,Vector3.ZERO,Vector3(.65,.48,.65),"#ffbd64",1.65)
		var light:=OmniLight3D.new();flame.add_child(light);light.light_color=Color("#ffb661");light.light_energy=2.1;light.omni_range=5.6
		light_sources.append(light)
		wick_glows.append(flame.get_child(0) as MeshInstance3D)
		lights.append(flame)
		var shimmer:=art.group(self,Vector3(here.x,-.055,-1.88));reflections.append(shimmer)
		for j in 4:
			var ripple:=night.glow(shimmer,Vector3(sin(j*2.)*.13,0,-j*.25),Vector3(.34-j*.044,.014,.09),"#ca975e",.54)

		var guest:=art.courier(self);preload("res://zephyr_people.gd").new().costume(guest,"priest" if i%2 else "miller");patrons.append(guest)
		var cup:=art.group(guest.get_node("ArmR"),Vector3(0,-.43,.09))
		art.cyl(cup,Vector3.UP*.04,.09,.14,.18,"#996c4b",10)
		art.cyl(cup,Vector3.UP*.132,.12,.12,.014,"#543d2e",10)
	# Hang the market sign from the outside post, clear of the landing socket.
	var sign_hanger:=art.group(self,Vector3(-3.98,2.75,.11))
	sign_hanger.rotation.y=1.03
	art.beam(self,Vector3(-3.52,3.25,-.76),sign_hanger.position+Vector3.UP*.50,.046,"#786044")
	art.beam(self,Vector3(-3.52,2.81,-.76),sign_hanger.position+Vector3.UP*.49,.036,"#786044")
	art.beam(sign_hanger,Vector3(-.96,.5,0),Vector3(.96,.5,0),.058,"#786044")
	for dx in [-.81,.81]:
		art.beam(sign_hanger,Vector3(dx,0,0),Vector3(dx,.50,0),.024,"#ab9469")
	wooden_sign=art.group(sign_hanger)
	art.box(wooden_sign,Vector3.ZERO,Vector3(1.95,.43,.10),"#4b503f")
	signboard=night.label(wooden_sign,Vector3(0,0,-.061),"今日收市",face,"#ffdf9c")
	signboard.pixel_size=.008;signboard.billboard=BaseMaterial3D.BILLBOARD_DISABLED;signboard.rotation.y=PI
	signboard.double_sided=false;signboard.outline_size=2
	var sign_reverse:=night.label(wooden_sign,Vector3(0,0,.061),"等末班船",face,"#ffdf9c")
	sign_reverse.pixel_size=.008;sign_reverse.billboard=BaseMaterial3D.BILLBOARD_DISABLED;sign_reverse.rotation.z=PI
	sign_reverse.double_sided=false;sign_reverse.outline_size=2
	plaque=night.label(self,Vector3(1.57,.58,-1.48),"伊娅 · 窑工 · 船夫\n西湾搬家公司",face,"#e4c795")
	plaque.pixel_size=.0045
	plaque.billboard=BaseMaterial3D.BILLBOARD_DISABLED
	plaque.double_sided=false
	plaque.rotation.y=PI
	plaque.outline_size=0
	art.box(plaque,Vector3(0,0,-.051),Vector3(1.64,.49,.085),"#45554c")
	for dx in [-.74,.74]:
		art.ball(plaque,Vector3(dx,.16,0),Vector3(.045,.045,.025),"#c5a06b",true)
		art.box(plaque,Vector3(dx,-.23,-.10),Vector3(.089,.55,.09),"#7a6146")
	stair_worker=art.courier(self,true)
	people_costume_for_steps()
	stair_pose(1. if lit else 0.,0.)
	animate(END_OF_SHIFT if lit else -1.)

func people_costume_for_steps()->void:
	preload("res://zephyr_people.gd").new().costume(stair_worker,"miller")
	worker_face.bind(stair_worker,.70)
	worker_grip=art.group(stair_worker.get_node("ArmR"),Vector3(.02,-.45,.12))
	apprentice=art.courier(self,true);apprentice.scale=Vector3.ONE*.73
	preload("res://bell_household.gd").new().dress(apprentice)
	var hood:=art.ball(apprentice,Vector3(0,1.87,-.05),Vector3(.91,.48,.71),"#688c83",true)
	hood.rotation.z=.12
	apprentice_face.bind(apprentice,1.74)
	apprentice_grip=art.group(apprentice.get_node("ArmL"),Vector3(0,-.44,.12))
	lunch_pail=art.group(self)
	art.cyl(lunch_pail,Vector3.DOWN*.10,.16,.20,.28,"#a86a41",12)
	pail_cloth=art.group(lunch_pail,Vector3.UP*.055)
	art.cyl(pail_cloth,Vector3.ZERO,.213,.19,.065,"#d5a45d",12)
	supper_roll=preload("res://zephyr_people.gd").new().loaf(self,Vector3.ZERO)
	supper_roll.scale=Vector3.ONE*.56
	supper_roll.hide()
	var wrap:=art.box(pail_cloth,Vector3(0,.035,0),Vector3(.31,.04,.22),"#a94e3b")
	wrap.rotation.y=.28
	art.box(wrap,Vector3(.065,.025,0),Vector3(.034,.015,.22),"#efc98d")
	for side in [-1,1]:art.beam(lunch_pail,Vector3(.16*side,.03,0),Vector3(.12*side,.22,0),.018,"#946843")
	art.beam(lunch_pail,Vector3(-.12,.22,0),Vector3(.12,.22,0),.023,"#b68d58")

func stair_pose(crossing:float,reach:float,pass_pail:=0.)->void:
	var stride:=sin(crossing*TAU*2.5)*sin(PI*crossing)
	var tread:=crossing*5.
	var planted:float=(floor(tread)+smoothstep(.18,.82,fmod(tread,1.)))/5.
	stair_worker.position=Vector3(.77-.07*reach,lerpf(.18,.62,planted)+absf(stride)*.045,lerpf(1.22,2.82,crossing)+.07*reach)
	stair_worker.rotation=Vector3(-.09*reach,lerpf(-.14*reach,1.23,smoothstep(.66,1.,crossing)),0.)
	stair_worker.get_node("LegR").rotation.x=-.68*reach+.54*stride
	stair_worker.get_node("LegL").rotation.x=-.54*stride
	stair_worker.get_node("ArmR").rotation.x=lerpf(-.38,-1.16,smoothstep(.82,1.,crossing))+.68*pass_pail
	stair_worker.get_node("ArmL").rotation.z=-.18-.57*reach+.22*stride
	stair_worker.get_node("ArmL").rotation.x=-.12-.32*stride
	var step_out:=smoothstep(.53,1.,crossing)
	apprentice.position=Vector3(lerpf(2.06,1.57,step_out),.62+.035*absf(sin(step_out*TAU)),lerpf(3.13,3.01,step_out))
	apprentice.rotation.y=-1.86
	apprentice.get_node("ArmR").rotation.z=.18+.85*reach-.42*pass_pail
	apprentice.get_node("ArmL").rotation.x=-.22-.93*step_out+.29*pass_pail
	apprentice.get_node("LegL").rotation.x=sin(step_out*TAU)*.44
	apprentice.get_node("LegR").rotation.x=-sin(step_out*TAU)*.44
	lunch_pail.scale=Vector3.ONE*1.12
	pail_cloth.rotation.z=-.20*pass_pail
	lunch_pail.global_position=worker_grip.global_position.lerp(apprentice_grip.global_position,pass_pail)+Vector3.DOWN*.239
	var eye_time:=crossing*3.2+reach*1.5+pass_pail*.6
	var watch_child:=smoothstep(.48,.96,crossing)
	worker_face.perform(1.,eye_time,Vector2(lerpf(.12,.25,watch_child),lerpf(.20+.29*reach,.19,watch_child)),lerpf(-.58,.71,watch_child),false)
	apprentice_face.perform(1.,eye_time,Vector2(.15-.19*step_out,lerpf(.12+.23*reach,-.19,step_out)),lerpf(-.25,.82,step_out),false)

func seat_regular()->void:
	if local_worker!=null:return
	local_worker=art.courier(self,true);preload("res://kiln_commuter.gd").new().dress(local_worker)
	local_worker.position=Vector3(2.36,.62,2.86);local_worker.rotation.y=-2.70;local_worker.scale=Vector3.ONE*.78
	var meal:=preload("res://zephyr_people.gd").new().loaf(local_worker,Vector3(0,1.12,.45))
	meal.scale=Vector3.ONE*.6
	local_worker.get_node("ArmR").rotation.x=-1.12
func gather_awning(gathered:float)->void:
	awning.scale.x=lerpf(1.,.067,gathered)
	cloth_roll.scale=Vector3(1.+gathered*1.35,1.,1.+gathered*1.35)

func winch_pose(t:float,recovery_time:=0.)->void:
	var return_to_work:=1.-smoothstep(.78,1.46,recovery_time)
	var aside:=smoothstep(0.,.72,t)*return_to_work
	gather_awning(smoothstep(0.,.62,t)*return_to_work)
	wooden_sign.rotation.x=-PI*.5*aside
	baker.position=Vector3(-2.10,.18,-.40).lerp(Vector3(-1.92,.18,.59),aside)
	keeper.position=Vector3(.35,.18,.65).lerp(Vector3(.57,.18,.88),aside)
	baker.rotation.y=lerp_angle(.35,1.88,aside)
	keeper.rotation.y=lerp_angle(-2.8,-2.17,aside)
	for resident:Node3D in [baker,keeper]:
		var step:=sin(TAU*aside)*.32
		resident.get_node("LegR").rotation.x=step
		resident.get_node("LegL").rotation.x=-step
		resident.get_node("ArmR").rotation.x=-.34
		resident.get_node("ArmL").rotation.x=-.19
	torch.hide();baker_taper.hide();handlight.hide();keeper_taper.hide()

func animate(t:float)->void:
	if marquee!=null:marquee.visible=t>3.4
	for j in windows.size():windows[j].visible=t>2.3+j*.32
	var approach:=smoothstep(.12,1.07,t)
	var first_transfer:=smoothstep(1.33,1.88,t)
	var second_transfer:=smoothstep(1.97,2.52,t)
	var travel:=first_transfer+second_transfer
	if t<0.:
		winch_pose(0.)
	else:
		gather_awning(1.-smoothstep(1.92,2.72,t))
		baker.position=Vector3(-1.92,.18,.59).lerp(Vector3(-1.00,.18,-.48),approach)
		baker.rotation.y=lerp_angle(1.88,.87,approach)
		keeper.position=Vector3(lerpf(.57,-.03,smoothstep(.12,1.12,t))+travel*1.60,.18,.81)
		keeper.rotation.y=-2.90
		var tending:=smoothstep(.38,1.10,t)*(1.-smoothstep(1.38,1.81,t))
		baker.get_node("ArmR").rotation.x=-.34-tending*.92
		baker.get_node("LegR").rotation.x=.36*sin(TAU*approach)
		baker.get_node("LegL").rotation.x=-.36*sin(TAU*approach)
		var carrying:=smoothstep(.63,1.22,t)*(1.-smoothstep(2.70,3.22,t))
		keeper.get_node("ArmR").rotation.x=-.34-.87*carrying
		keeper.get_node("LegR").rotation.x=.43*sin(travel*TAU*1.5)
		keeper.get_node("LegL").rotation.x=-.43*sin(travel*TAU*1.5)
		var wick:=lights[0].global_position
		# The tapers meet the clay openings on opposite sides of the jar.
		carry_flame(baker,baker_taper,torch,wick+Vector3(-.30,0,-.29),tending,t<1.70)
		var relay_wick:=wick.lerp(lights[2].global_position,travel*.5)+Vector3(.04,.02,.40)
		carry_flame(keeper,keeper_taper,handlight,relay_wick,1.,t>=1.25 and t<2.88)
	lampholder.visible=t>=0
	for i in 3:
		lights[i].visible=t>=1.25+i*.64
		reflections[i].visible=lights[i].visible
		var ignition:=smoothstep(1.25+i*.64,1.54+i*.64,t)
		light_sources[i].light_energy=1.80*ignition
		wick_glows[i].scale=Vector3(.65,.48,.65)*lerpf(.14,1.,ignition)
		var u:=smoothstep(2.30+i*.36,5.56+i*.22,t)
		patrons[i].visible=u>0
		var pace:=sin(u*TAU*4.)*sin(PI*u)
		# The market folk come out from the stove side and leave the stair landing clear.
		patrons[i].position=Vector3(lerpf(-4.22,-2.65+i*1.05,u),.18+absf(pace)*.035,.75+i*.14)
		patrons[i].rotation.y=lerp_angle(1.42,-2.2+i*.24,smoothstep(.72,1.,u))
		patrons[i].get_node("LegL").rotation.x=.43*pace
		patrons[i].get_node("LegR").rotation.x=-.43*pace
		patrons[i].get_node("ArmL").rotation.x=-.12-.27*pace
		patrons[i].get_node("ArmR").rotation.x=-.63-.55*smoothstep(4.73+i*.20,5.81+i*.13,t)
	wooden_sign.rotation.x=(PI*smoothstep(2.15,2.75,t)-PI*.5*(1.-smoothstep(.10,.84,t))) if t>=0. else 0.
	if t>=0.:
		stair_pose(smoothstep(4.95,6.72,t),0.,smoothstep(6.73,7.32,t))
		open_supper(t)
	plaque.visible=t>4.5
	if night_water:reflect_wicks()

func open_supper(t:float)->void:
	var unwrap:=smoothstep(7.23,7.70,t)
	var raise_roll:=smoothstep(7.68,8.25,t)
	if t>=7.23:
		var at_meal:=unwrap*(1.-raise_roll)
		apprentice_face.perform(1.,t,Vector2(-.04+.12*at_meal,-.19+.56*at_meal),.82,false)
	pail_cloth.rotation.x=-1.19*unwrap
	pail_cloth.position=Vector3(0,.055+.135*unwrap,-.14*unwrap)
	apprentice.get_node("ArmR").rotation=Vector3(-.30-1.28*raise_roll,0.,.18-.56*unwrap)
	supper_roll.visible=unwrap>.1
	var loaf_in_pail:=lunch_pail.to_global(Vector3(.015,.09,.05))
	var loaf_in_hand:=apprentice.get_node("ArmR") as Node3D
	supper_roll.global_position=loaf_in_pail.lerp(loaf_in_hand.to_global(Vector3(-.01,-.47,.13)),raise_roll)
	supper_roll.rotation=Vector3(.18,.38,-.23*raise_roll)

func carry_flame(person:Node3D,stick:MeshInstance3D,flame:Node3D,wick:Vector3,reach:float,lit:bool)->void:
	stick.visible=lit;flame.visible=lit
	if not lit:return
	var grasp:=person.to_local(person.get_node("ArmR").to_global(Vector3(.0,-.36,.11)))
	var target:=person.to_local(wick)
	var tip:Vector3=(grasp+Vector3(.08,.82,.25)).lerp(target,reach)
	flame.position=tip
	stick.position=(grasp+tip)*.5
	stick.quaternion=Quaternion(Vector3.UP,grasp.direction_to(tip))
	stick.scale.y=grasp.distance_to(tip)
