extends RefCounted

const SURFACE:=preload("res://harbour_materials.gd")
var art:=preload("res://workshop.gd").new()
var craft:=preload("res://coastal_craft.gd").new()

func build(port:Node3D,valley:Node3D)->void:
	var street:=art.group(port)
	street.name="WhiteSailWaterfront"
	basin_outlet(port,valley)
	preload("res://coast_headlands.gd").sea_gate(port)
	outer_pilot_station(port)
	landing_road(street,valley)
	terrace_lane(street,valley)
	var shed:=site(street,valley,Vector2(-11.,-11.3),-.16)
	store(shed,10.8,5.6,3.18,"#c1a47f","#95664c",true)
	preload("res://white_sail_exchange.gd").new().ropewalk(shed)
	preload("res://white_sail_exchange.gd").new().open_warehouse(shed)
	
	hoist(shed,2.35,3.82,2.98)
	var sail_loft:=site(street,valley,Vector2(1.1,-13.0),.21)
	store(sail_loft,6.8,6.1,5.5,"#e2d3b2","#ad684e")
	board_gate(sail_loft,-1.2,1.6,2.82)
	for x in [-2.13,.0,2.13]:shutter(sail_loft,Vector3(x,4.12,3.10))
	# The sail loft has an open loggia over the passage.
	art.box(sail_loft,Vector3(1.57,2.84,3.78),Vector3(3.60,.24,1.78),"#917356")
	for x in [.05,1.60,3.05]:
		art.beam(sail_loft,Vector3(x,0.,4.40),Vector3(x,2.82,4.40),.10,"#6b624e")
	for y in [3.05,3.54]:
		art.beam(sail_loft,Vector3(-.14,y,4.48),Vector3(3.30,y,4.48),.054,"#726b54")
	for j in 6:
		var x:=j*.66-.07
		art.beam(sail_loft,Vector3(x,2.89,4.48),Vector3(x,3.58,4.48),.043,"#79715a")
	var customs:=site(street,valley,Vector2(11.1,-12.6),-.29)
	store(customs,8.4,5.0,3.94,"#d2bb91","#a86341")
	for x in [-2.65,0.,2.65]:
		arched_entry(customs,x,2.53)
	preload("res://white_sail_exchange.gd").new().customs_porch(customs)
	var annex:=art.group(customs,Vector3(4.55,0.,-.54))
	store(annex,3.6,3.7,6.55,"#d2b991","#b87653")
	shutter(annex,Vector3(0,5.12,1.90))
	var net_house:=site(street,valley,Vector2(22.,-3.4),-.58)
	store(net_house,6.50,4.60,2.92,"#cdb18b","#88745f")
	board_gate(net_house,0.,2.85,2.12)
	# Open side shed for wet nets and baskets, on the ground behind the crane.
	var lean:=art.group(net_house,Vector3(-3.76,0,1.3))
	var roof:=art.box(lean,Vector3(-.60,2.18,0),Vector3(2.9,.19,3.38),"#99846a")
	roof.rotation.z=.24
	for z in [-1.45,1.45]:
		art.beam(lean,Vector3(-1.89,0,z),Vector3(-1.89,1.92,z),.086,"#7d6d56")
	for j in 3:
		var roll:=art.cyl(lean,Vector3(-.95+(j%2)*.63,.31+floorf(j*.5)*.47,.23),.29,.31,1.61,"#848a6b",12)
		roll.rotation.x=PI*.5
	art.jar(net_house,Vector3(1.97,-.01,2.61),.55,"#a58263")
	art.jar(net_house,Vector3(2.61,-.01,2.78),.43,"#b88c67")
	# A harbor arm and descending landing flank the open water used by the ferry.
	quay(street,Vector3(14.,-.21,11.1),Vector3(29.,-.28,15.1),3.7)
	quay(street,Vector3(29.,-.28,15.1),Vector3(38.,-.28,23.6),3.15)
	for j in 5:
		var rung:=art.box(street,Vector3(24.+j*.38,-.18-.30*j,14.61+j*.51),Vector3(3.6,.62,.85),"#bba584")
		rung.rotation.y=-.26
	var lamp:=art.group(street,Vector3(37.2,0.,22.8))
	art.cyl(lamp,Vector3.UP*.79,.66,.52,2.08,"#c3ab87",8)
	art.cyl(lamp,Vector3.UP*1.96,.56,.38,.35,"#9c7960",8)
	craft.batch(street,300.,25.)
	# Raised after the static waterfront is batched; keep the working sail in its own frame.
	repair_sail(site(port,valley,Vector2(-27.,-12.4),-.91))

# A lane rises past the work court by two short flights. The high houses and
# their planted retaining walls give the previously bare hillside a street face.
func terrace_lane(street:Node3D,valley:Node3D)->void:
	var stone:=preload("res://quarry_stone.gd").blocks("#b9a682","#796d58")
	var streetline:=art.group(street)
	for shelf:Vector3 in [Vector3(-36.,-16.9,23.),Vector3(-10.,-17.6,20.),Vector3(-39.,-31.2,40.),Vector3(-2.,-32.2,30.),Vector3(16.,-22.1,28.),Vector3(34.,-24.5,10.)]:
		var local:=Vector2(shelf.x,shelf.y)
		var terrace:=site(streetline,valley,local,.034*sin(shelf.x))
		var fall:=1.95 if shelf.y< -29. else 1.23
		var wall:=art.box(terrace,Vector3(0.,.06,0.),Vector3(shelf.z,fall*1.8,1.0),"#b9a583")
		wall.material_override=stone
		for j in ceili(shelf.z/2.9):
			var count:=ceili(shelf.z/2.9)
			var at:=(j+.5)*shelf.z/count-shelf.z*.5
			art.box(terrace,Vector3(at,fall*.9+.12,.02),Vector3(shelf.z/count-.045,.20,1.25),"#d4be94")
	var houses:=[Vector4(-49.,-25.8,6.6,3.35),Vector4(-18.6,-26.4,6.3,4.3),Vector4(-6.7,-24.8,7.1,4.65),
		Vector4(-39.4,-39.1,7.7,4.8),Vector4(-27.1,-41.,5.7,6.15),Vector4(-13.7,-39.2,6.2,4.),Vector4(8.,-28.8,6.3,4.35),Vector4(18.,-29.8,7.20,4.35),Vector4(23.3,-33.1,4.12,5.45),Vector4(35.,-30.2,6.1,3.94)]
	var walls:=["#e2c9a8","#dba277","#e7d5b3","#e4c49a","#c49b80","#b9b7a7"]
	for j in houses.size():
		var house:Vector4=houses[j]
		var at:=site(streetline,valley,Vector2(house.x,house.y),.16*sin(1.87*j+.32))
		store(at,house.z,4.8,house.w,walls[j%walls.size()],"#aa6248" if j%2==0 else "#946044")
		for x:float in [-.26,.24]:
			shutter(at,Vector3(x*house.z,house.w*.65,2.43))
		if j in [1,3,4]:
			var deck:=art.box(at,Vector3(.22*house.z,house.w*.48,2.83),Vector3(2.55,.22,.98),"#b7a482")
			deck.material_override=stone
			for end in [-1.,1.]:
				art.beam(at,Vector3(.22*house.z+end*1.14,house.w*.48,3.25),Vector3(.22*house.z+end*1.14,house.w*.48+.76,3.25),.062,"#566661")
			art.beam(at,Vector3(.22*house.z-1.2,house.w*.48+.75,3.25),Vector3(.22*house.z+1.2,house.w*.48+.75,3.25),.055,"#596661")
		for station in [-.28,.28]:
			var core:=at.to_global(Vector3(station*house.z,0.,0.))
			valley.block(Vector2(core.x,core.z),2.1)
		var chimney:=art.box(at,Vector3(-.24*house.z,house.w+.75,-.70),Vector3(.6,1.73,.63),"#d9bc97")
		art.box(chimney,Vector3(0.,.47,0.),Vector3(1.25,.12,1.25),"#96674e")
	for flight:Vector4 in [Vector4(-23.2,-8.5,-22.7,.22),Vector4(-23.8,-23.3,-34.9,-.21)]:
		var length:=flight.y-flight.z
		for j in ceili(length/.62):
			var z:=flight.y-j*.62
			var x:=flight.x+(flight.y-z)*flight.w
			var node:=site(streetline,valley,Vector2(x,z),-flight.w)
			var step:=art.box(node,Vector3(0.,.055,0.),Vector3(2.6,.30,.79),"#c6b394")
			step.material_override=stone
	var grove:Array[Transform3D]=[]
	for entry:Vector3 in [Vector3(-54,-22,4.78),Vector3(-32,-34,5.6),Vector3(-12,-33,4.42),Vector3(-4,-45,5.1),Vector3(-42,-48,5.5),Vector3(-3,-20,3.55),Vector3(-20.6,-9.8,3.68),Vector3(5.7,-12.0,3.68),Vector3(17.6,-14.5,4.60),Vector3(25.,-13.,3.85),Vector3(11.2,-23.,3.95),Vector3(31.,-25.8,5.3),Vector3(25.3,-39.,4.8)]:
		var w:=street.to_global(Vector3(entry.x,0.,entry.y))
		var at:Vector3=valley.surface(Vector2(w.x,w.z))
		var shade:=entry.z
		grove.append(Transform3D(Basis(Vector3.UP,entry.x*.91).scaled(Vector3(shade*.63,shade*.57,shade*.6)),at))
	preload("res://mediterranean_canopy.gd").stand(valley,preload("res://lodge_olive.gd").holm_oak(2),grove)

func site(street:Node3D,valley:Node3D,p:Vector2,yaw:float)->Node3D:
	var w:=street.to_global(Vector3(p.x,0,p.y))
	var h:Vector3=valley.surface(Vector2(w.x,w.z))
	var node:=art.group(street,street.to_local(h))
	node.rotation.y=yaw
	return node

func store(p:Node3D,w:float,d:float,h:float,plaster:String,clay:String,open_front:=false)->void:
	var base:=art.box(p,Vector3(0,-.47,0),Vector3(w+.23,1.32,d+.23),"#ad9a79")
	base.material_override=SURFACE.sample(0,"#b1a184",2.6,true,.65)
	
	var lime:=ShaderMaterial.new()
	lime.shader=preload("res://port_limewash.gdshader")
	lime.set_shader_parameter("plaster",Color(plaster))
	lime.set_shader_parameter("mineral",Color("#41646a") if w>7. else Color("#a36a50"))
	lime.set_shader_parameter("base_height",h*.5)
	lime.set_shader_parameter("lime",preload("res://art/limestone_scan.jpg"))
	if open_front:
		for side:float in [-1.,1.]:
			art.box(p,Vector3(side*(w*.5-.14),h*.5,0.),Vector3(.28,h,d),plaster).material_override=lime
		art.box(p,Vector3(0,h*.5,-d*.5+.13),Vector3(w,h,.26),plaster).material_override=lime
		art.box(p,Vector3(0,h-.27,d*.5-.13),Vector3(w,.55,.26),plaster).material_override=lime
		for pier:Vector2 in [Vector2(-4.75,1.30),Vector2(-.32,.87),Vector2(4.28,2.24)]:
			art.box(p,Vector3(pier.x,h*.5,d*.5-.13),Vector3(pier.y,h,.26),plaster).material_override=lime
	else:
		art.box(p,Vector3(0,h*.5,0),Vector3(w,h,d),plaster).material_override=lime
	art.box(p,Vector3(0,h-.04,0),Vector3(w+.13,.16,d+.14),"#dbc9a7")
	preload("res://island_pantiles.gd").cover(p,w,d,h,clay)
	var hw:=w*.5+.3
	var hd:=d*.5+.32
	var rise:=d*.24
	for side:float in [-1.,1.]:
		var face:=art.group(p,Vector3(side*w*.5,0,0))
		face.rotation.y=side*PI*.5
		var end:=SurfaceTool.new();end.begin(Mesh.PRIMITIVE_TRIANGLES)
		for v:Vector3 in [Vector3(-d*.5,h,0),Vector3(0,h+rise-.04,0),Vector3(d*.5,h,0)]:
			end.set_normal(Vector3.BACK);end.add_vertex(v)
		var panel:=MeshInstance3D.new();panel.mesh=end.commit()
		panel.material_override=lime;face.add_child(panel)
		art.box(face,Vector3(0,h+.24,.06),Vector3(.70,.43,.09),"#62675a")
		for j in 3:art.box(face,Vector3(0,h+.10+j*.14,.12),Vector3(.75,.055,.08),"#9b856b")
		if side<0.:shutter(face,Vector3(0,minf(h*.54,2.68),.05))

func board_gate(p:Node3D,x:float,width:float,front:float)->void:
	var g:=art.group(p,Vector3(x,0.,front+.24))
	art.box(g,Vector3.UP*1.20,Vector3(width,2.4,.16),"#3c514c")
	for j in 5:
		var door:=art.box(g,Vector3((j-2)*width*.20,1.17,.08),Vector3(width*.19,2.29,.14),"#607364")
		door.material_override=SURFACE.sample(1,"#627566",1.65,true,.53)
	art.beam(g,Vector3(-width*.45,.25,.18),Vector3(width*.45,2.08,.18),.083,"#71604a")
	art.box(g,Vector3(0,2.47,.04),Vector3(width+.36,.23,.35),"#b5a27e")

func shutter(p:Node3D,v:Vector3)->void:
	art.window(p,v,.82,1.16)
	var angle:=.28+.20*sin(p.global_position.x*.73+v.x)
	for side:float in [-1.,1.]:
		var hinge:=art.group(p,v+Vector3(side*.46,0,.15))
		hinge.rotation.y=-side*angle
		art.box(hinge,Vector3(side*.184,0,0),Vector3(.368,1.18,.075),"#496760")
		for i in 7:
			var slat:=art.box(hinge,Vector3(side*.184,-.44+i*.142,.049),Vector3(.29,.092,.063),"#638273")
			slat.rotation.x=.32
		for y:float in [-.40,.40]:
			art.box(hinge,Vector3(side*.07,y,.085),Vector3(.21,.069,.035),"#47554e")

func arched_entry(p:Node3D,x:float,front:float)->void:
	var g:=art.group(p,Vector3(x,0.,front+.06))
	art.box(g,Vector3.UP*1.12,Vector3(1.62,2.24,.12),"#53685f")
	var upper:=art.cyl(g,Vector3(0,2.10,.02),.78,.78,.09,"#485c58",20)
	upper.rotation.x=PI*.5
	for bar in [-.46,.0,.46]:
		art.box(g,Vector3(bar,1.32,.105),Vector3(.075,2.61,.065),"#83927f")
	art.box(g,Vector3(0,1.85,.11),Vector3(1.54,.11,.075),"#919782")
	for i in 9:
		var ang:float=PI*(i+.5)/9.
		var voussoir:=art.box(g,Vector3(.89*cos(ang),2.12+.87*sin(ang),.16),Vector3(.37,.28,.32),"#dfcaa4")
		voussoir.rotation.z=ang-PI*.5
	for side:float in [-1.,1.]:art.box(g,Vector3(side*.89,1.05,.13),Vector3(.24,2.12,.30),"#d6c19f")

func hoist(p:Node3D,x:float,y:float,z:float)->void:
	art.beam(p,Vector3(x,y,z-.4),Vector3(x,y,z+1.6),.13,"#675643")
	art.beam(p,Vector3(x,y-1.,z),Vector3(x,y,z+1.16),.095,"#78644a")
	art.beam(p,Vector3(x,y-.1,z+1.49),Vector3(x,y-1.36,z+1.49),.034,"#8d744b")

func quay(p:Node3D,a:Vector3,b:Vector3,width:float)->void:
	var node:=art.group(p,(a+b)*.5)
	node.rotation.y=-atan2(b.z-a.z,b.x-a.x)
	var length:=a.distance_to(b)
	var wall:=art.box(node,Vector3.DOWN*2.48,Vector3(length+.10,4.9,width),"#a99b80")
	wall.material_override=SURFACE.sample(0,"#a99a7d",2.8,true,.68)
	for i in ceili(length/2.):
		var count:=ceili(length/2.)
		art.box(node,Vector3((i+.5)*length/count-length*.5,.05,0),Vector3(length/count-.045,.27,width+.18),"#c9b793")
	for side:float in [-1.,1.]:
		var x:=side*length*.36
		art.cyl(node,Vector3(x,.33,width*.33),.19,.18,.66,"#6b6253",8)

func landing_road(street:Node3D,valley:Node3D)->void:
	# Build a battered quay around the exposed edge of the harbor basin.
	var rim:Array[Vector2]=[Vector2(-78,28),Vector2(-65,22),Vector2(-55,20),Vector2(-49,26.7),Vector2(-39,25.1),Vector2(-35,15.3),Vector2(-29,15.5),Vector2(-18,16.2),Vector2(-11,14.),Vector2(-8,14.)]
	preload("res://white_sail_net_quay.gd").new().net_quay(street.get_parent(),street,valley,rim)
	var shore:=art.group(street)
	var stone:=preload("res://quarry_stone.gd").blocks("#b1a187","#837d6e")
	for i in rim.size()-1:
		var a:=rim[i]
		var b:=rim[i+1]
		var mid:=(a+b)*.5
		var leg:=art.group(shore,Vector3(mid.x,0,mid.y))
		leg.rotation.y=-(b-a).angle()
		var length:=a.distance_to(b)
		var coping:=.12 if i>2 else -.15
		var body:=art.box(leg,Vector3(0,coping-2.1,-1.55),Vector3(length+.32,4.2,3.5),"#ab9c81")
		body.material_override=stone
		var blocks:=ceili(length/2.8)
		for j in blocks:
			var x:=(j+.5)*length/blocks-length*.5
			var block:=art.box(leg,Vector3(x,coping+.06+.043*sin(j+i),-1.55),Vector3(length/blocks-.055,.30,3.6+.19*sin(i+j)),"#c5b398")
			block.material_override=SURFACE.sample(0,"#c2af91",3.,true,.46)
		if i in [3,5,7]:
			for x in [-2.05,2.05]:
				art.cyl(leg,Vector3(x,coping+.44,-.53),.22,.24,.64,"#6f6351",8)
				art.cyl(leg,Vector3(x,coping+.79,-.53),.31,.30,.14,"#6e6456",8)
		if i<5 or i==6:
			for j in 3:
				var x:=(j-1)*length*.36
				var volume:=Vector3(3.1+sin(j*1.4+i),1.6,2.80+.42*cos(i))
				craft.outcrop(leg,Vector3(x,-.92+.18*cos(i+j),.63+.51*sin(i*2+j)),volume,784+i*4+j)
	var stairs:=art.group(shore,Vector3(-25,.16,15.6))
	stairs.rotation.y=-.14
	for j in 6:
		var tread:=art.box(stairs,Vector3(0,-.26*j-.25,j*.64),Vector3(4.6,.50,.69),"#b8a58b")
		tread.material_override=stone
	var cooper:=site(street,valley,Vector2(-42.,-15.),.19)
	store(cooper,6.5,4.9,3.55,"#c5af8a","#bb8460")
	shipwright_front(cooper,6.5,4.9,3.55)
	var wing:=art.group(cooper,Vector3(3.85,0.,-.60))
	store(wing,2.6,3.6,2.42,"#b9a68a","#a27052")
	var ridge:=site(street,valley,Vector2(-31.,-22.),-.32)
	store(ridge,5.1,4.4,5.85,"#dfcaa5","#ac795c")
	shipwright_front(ridge,5.1,4.4,5.85)
	shutter(ridge,Vector3(0,4.00,2.25))
	var yard:=site(street,valley,Vector2(-27.,-12.4),-.91)
	var head:=Vector3(-4.18,7.03,0.)
	var clew:=Vector3(4.30,2.34,0.)
	art.beam(yard,Vector3(head.x,0.,0.),head+Vector3.UP*.36,.14,"#64533e")
	art.beam(yard,Vector3(clew.x,0.,0.),clew+Vector3.UP*.39,.11,"#705e47")
	art.beam(yard,head-Vector3(.3,-.17,0.),clew+Vector3(.37,-.20,0.),.115,"#746447")
	art.beam(yard,head+Vector3.UP*.21,Vector3(-4.92,0.,-1.9),.032,"#99866a")
	art.beam(yard,Vector3(-2.67,.87,.38),Vector3(-3.62,.18,1.15),.036,"#8f7957")

func shipwright_front(shop:Node3D,w:float,d:float,h:float)->void:
	# The paint wraps the gable as well as the front, so it reads on approach.
	art.box(shop,Vector3(0,.38,0),Vector3(w+.14,.78,d+.14),"#365767")
	art.box(shop,Vector3(0,.81,0),Vector3(w+.15,.11,d+.15),"#80959a")
	for gable in [false,true]:
		var face:=art.group(shop,Vector3(-w*.5-.06,0.,0.) if gable else Vector3(0.,0.,d*.5+.06))
		if gable:face.rotation.y=-PI*.5
		var width:=2.50 if gable else 2.09
		art.box(face,Vector3(0.,1.25,.015),Vector3(width+.27,2.54,.13),"#7c705b")
		for side:float in [-1.,1.]:
			var wing:=art.group(face,Vector3(side*width*.25,1.22,.12))
			art.box(wing,Vector3.ZERO,Vector3(width*.49,2.37,.13),"#294759")
			for j in 4:
				art.box(wing,Vector3((j-1.5)*width*.125,0.,.09),Vector3(width*.115,2.31,.055),"#365d75" if j%2==0 else "#3e6577")
			var brace:=art.box(wing,Vector3(0.,-.08,.14),Vector3(width*.45,.11,.06),"#69828a")
			brace.rotation.z=side*.15
		art.box(face,Vector3(0.,2.59,.14),Vector3(width+.44,.16,.45),"#a29475")
		if h<4. and gable:art.box(face,Vector3(0.,2.94,.08),Vector3(1.39,.15,.13),"#42687a")

func repair_sail(yard:Node3D)->void:
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 10:
		for i in 18:
			for child:Vector2 in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(0,1)]:
				var uv:=Vector2((i+child.x)/18.,(j+child.y)/10.)
				var spar:=Vector3(lerpf(-4.18,4.30,uv.x),lerpf(7.03,2.34,uv.x)-.09,.07)
				var foot:=Vector3(lerpf(-2.67,4.11,uv.x),lerpf(.87,2.04,uv.x)-.11*sin(PI*uv.x),lerpf(.38,.11,uv.x))
				var at:=spar.lerp(foot,uv.y)
				at.z+=.72*sin(PI*uv.x)*sin(PI*uv.y)+.11*sin(uv.x*PI*7.)*sin(uv.y*PI)
				surface.set_uv(uv)
				surface.add_vertex(at)
	surface.generate_normals()
	var sheet:=MeshInstance3D.new()
	sheet.name="LateenSailOnRepairSpar"
	sheet.mesh=surface.commit()
	var cloth:=ShaderMaterial.new()
	cloth.shader=preload("res://white_sail_repair.gdshader")
	sheet.material_override=cloth
	yard.add_child(sheet)

func basin_outlet(port:Node3D,valley:Node3D)->void:
	# Keep the harbor level at the working pier. Feather its three exposed
	# edges down to the surrounding sea through a continuous apron of water.
	var main_sea:MeshInstance3D=valley.waters
	var outer_y:float=port.to_local(main_sea.global_position).y-.09
	var surface:=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 6:
		var u:=float(i)/6.
		var v:=float(i+1)/6.
		var inner:=water_rectangle(u,lerpf(-.9,outer_y,smoothstep(0.,1.,u)))
		var outer:=water_rectangle(v,lerpf(-.9,outer_y,smoothstep(0.,1.,v)))
		for side in 4:
			var next:=(side+1)%4
			for vertex:Vector3 in [inner[side],outer[next],inner[next],inner[side],outer[side],outer[next]]:
				surface.set_normal(Vector3.UP);surface.add_vertex(vertex)
	var sea:=MeshInstance3D.new();sea.name="HarborMouth";sea.mesh=surface.commit()
	sea.material_override=main_sea.material_override;sea.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	port.add_child(sea)

const BASIN := Rect2(-40.,15.,102.,88.)
const OUTER_BANK := Vector4(54.,3.,54.,54.)

static func basin_fraction(p:Vector2)->float:
	return maxf(maxf((BASIN.position.x-p.x)/OUTER_BANK.x,(p.x-BASIN.end.x)/OUTER_BANK.z),
				maxf((BASIN.position.y-p.y)/OUTER_BANK.y,(p.y-BASIN.end.y)/OUTER_BANK.w))

func water_rectangle(f:float,h:float)->PackedVector3Array:
	var r:=BASIN.grow_individual(f*OUTER_BANK.x,f*OUTER_BANK.y,f*OUTER_BANK.z,f*OUTER_BANK.w)
	return PackedVector3Array([Vector3(r.position.x,h,r.position.y),Vector3(r.end.x,h,r.position.y),
			Vector3(r.end.x,h,r.end.y),Vector3(r.position.x,h,r.end.y)])

# The east entrance sits down the sightline of the arriving truck. The working
# basin and the pilot boat's return lane stay clear between this point and town.
func outer_pilot_station(port:Node3D)->void:
	var rocks:=preload("res://coast_headlands.gd")
	for cape:Vector4 in [Vector4(58.,25.,11.,6.1),Vector4(70.,33.8,16.,12.1),Vector4(83.,41.9,16.3,14.8),Vector4(95.,50.,14.,13.55),Vector4(104.,57.,12.6,8.2),Vector4(115.,61.,7.2,4.8)]:
		rocks.cape_beds(port,cape,-5.1,.62)
	var houses:=art.group(port)
	for spec:Vector4 in [Vector4(68.5,33.2,7.21,-.14),Vector4(81.2,41.4,9.84,-.20),Vector4(86.8,42.1,10.48,-.12)]:
		var home:=art.group(houses,Vector3(spec.x,spec.z+.02,spec.y))
		home.rotation.y=spec.w
		var dye:="#e2c6a6" if spec.x<80. else "#cbb78f"
		var width:=4.6 if spec.x<80. else 5.15
		store(home,width,3.65,2.9,dye,"#a2684e")
		shutter(home,Vector3(.85,1.55,1.85))
		art.box(home,Vector3(0,-.60,0),Vector3(width+.22,1.19,3.85),"#ad9c7e").material_override=SURFACE.sample(0,"#b6a386",2.4,true,.65)
		art.box(home,Vector3(-.93,3.72,-.22),Vector3(.47,1.29,.54),"#c5b189")
		art.box(home,Vector3(-.93,4.41,-.22),Vector3(.60,.13,.65),"#976348")
	craft.batch(houses,260.,18.)