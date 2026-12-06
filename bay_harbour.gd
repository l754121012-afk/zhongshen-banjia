extends Node3D
const Art=preload("res://workshop.gd")
var art:=Art.new()
var town=preload("res://district.gd").new()
func build()->void:
	north_shore()
	for i in 5:
		var p:=Vector3(16+i*15,-2.26,-25-i%2*4)
		var boat:=art.group(self,p)
		boat.rotation.y=0.42+i*0.55
		art.ball(boat,Vector3.ZERO,Vector3(4.8,0.70,1.64),Art.WOOD,true)
		art.beam(boat,Vector3.ZERO,Vector3(0,3.8,0),0.06,Art.WOOD)
		var sail:=SurfaceTool.new()
		sail.begin(Mesh.PRIMITIVE_TRIANGLES)
		for pt:Vector3 in [Vector3(0,3.65,0),Vector3(-1.85,0.65,0.05),Vector3(0,0.72,0.29)]:
			sail.set_normal(Vector3.BACK)
			sail.add_vertex(pt)
		var sheet:=MeshInstance3D.new()
		sheet.mesh=sail.commit()
		var cotton:=art.material(Art.CREAM).duplicate() as StandardMaterial3D
		cotton.cull_mode=BaseMaterial3D.CULL_DISABLED
		sheet.material_override=cotton
		boat.add_child(sheet)
	# Blue shade cloth, flowering vines and terracotta at playable stops.
	for site in [Vector3(-5,0,-2.65),Vector3(3,0,11.9),Vector3(175,0,10.1)]:
		if site.x==3.:
			var fabric:=ShaderMaterial.new()
			fabric.shader=preload("res://port_suncloth.gdshader")
			fabric.set_shader_parameter("ambient_sway",true)
			fabric.set_shader_parameter("breeze",.53)
			fabric.set_shader_parameter("flax",Color("#e7d7ab"))
			fabric.set_shader_parameter("madder",Color("#3e7380"))
			fabric.set_shader_parameter("dye_strength",.94)
			var sheet:=PlaneMesh.new()
			sheet.subdivide_depth=13;sheet.subdivide_width=32
			var shade:=MeshInstance3D.new()
			shade.mesh=sheet;shade.material_override=fabric
			add_child(shade);shade.position=site+Vector3(0,3.10,.44);shade.rotation.y=PI
			shade.custom_aabb=AABB(Vector3(-2.2,-1.,-.15),Vector3(4.4,1.6,2.4))
		else:
			for j in 8:
				var awning:=art.box(self,site+Vector3(-1.96+j*0.55,2.75,0),Vector3(0.56,0.12,1.30),Art.CREAM if j%2 else "#367c98")
				awning.rotation.x=-0.14
		for side in [-1,1]:
			var foot:Vector3=site+Vector3(side*2.25,0,0)
			art.jar(self,foot,0.84,"#b96f54")
			if site.x==3.:
				preload("res://inn_door_vine.gd").new().plant(self,foot,side)
				continue
			for j in 6:
				var stem:=foot+Vector3(sin(j*1.4)*0.26,0.98+j*0.30,cos(j)*0.20)
				art.ball(self,stem,Vector3(0.65,0.48,0.52),"#608659",true)
				art.ball(self,stem+Vector3(0.12,0.12,0.15),Vector3(0.38,0.27,0.28),"#cc5981",true)
	var beacon:=Vector3(169,-2.0,20.5)
	art.ball(self,beacon,Vector3(11,4,9),"#beab88",true)
	art.cyl(self,beacon+Vector3.UP*5,2.0,1.2,7,Art.CREAM)
	art.cyl(self,beacon+Vector3.UP*8.9,1.55,1.55,0.45,Art.TEAL)
	art.ball(self,beacon+Vector3.UP*9.8,Vector3(1.55,1.8,1.55),Art.GOLD)
	art.cyl(self,beacon+Vector3.UP*10.9,1.70,0.05,1.25,Art.RED)

	# The port rises behind the temple, so the destination reads from the bridge.
	for row in 3:
		var x:=212.0+row*8.0
		for lot in range(-2,3):
			var z:=lot*7.5+row%2*2.3
			var h:=3.5+row*3.1+1.3*cos(lot*0.8)
			art.ball(self,Vector3(x,-2.7,z),Vector3(20,h*2.0,13),"#bda58a",true)
			var terrace:=Vector3(x,h-3.2,z)
			art.box(self,terrace,Vector3(7.2,0.68,6.8),"#d6c3a1")
			town.house(self,terrace+Vector3.UP*0.3,1.25+0.12*((lot+3)%3),"#f2e0c3")
			art.cypress(self,terrace+Vector3(-2.8,0.35,1.9),1.12)
	for k in 8:
		art.ball(self,Vector3(252+10*sin(k),-3,-64+k*16),Vector3(39,33+9*cos(k),32),"#8ca9a5",true)
	for site in [Vector3(-6,0.071,2),Vector3(185,0.071,1),Vector3(3,0.071,9),Vector3(167,0.071,11)]:
		var cellar:=is_equal_approx(site.x,-6.)
		var width:=7.45 if cellar else 9.8
		var depth:=4.45 if cellar else 5.8
		var paving:=art.box(self,site,Vector3(width,0.040,depth),"#cdc3a4")
		if site.x==3.:
			var mosaic:=ShaderMaterial.new()
			mosaic.shader=preload("res://lodge_mosaic.gdshader")
			paving.material_override=mosaic
		elif cellar:town.pave(paving,"#9d957c","#7d7965")
		else:town.pave(paving,"#c9ba9e","#a89d8b")
		if cellar:continue
		for dx in [-4.72,4.72]:
			art.box(self,site+Vector3(dx,0.030,0),Vector3(0.11,0.035,5.65),Art.TEAL)
		for dz in [-2.73,2.73]:
			if site.x==3. and dz<0.:
				art.box(self,site+Vector3(-1.62,.030,dz),Vector3(6.2,.035,.11),Art.TEAL)
				continue
			art.box(self,site+Vector3(0,0.030,dz),Vector3(9.45,0.035,0.11),Art.TEAL)
# Each cross-section rises from a submerged toe through the cliff to two
# planted benches, then descends back into the sea on the far side.
func shore_section(x:float,row:int)->Vector3:
	var cape:=.5+.5*cos((x-15.)*.055+.5*sin(x*.029))
	var tooth:=sin(x*.42)*1.02+sin(x*.24)*1.19
	var coast:=-39.+6.4*cape+sin(x*.11)*1.2+tooth
	var ends:=smoothstep(-39.,-17.,x)*(1.-smoothstep(198.,226.,x))
	var rise:=(4.6+5.5*cape+2.8*sin(x*.079)+1.1*sin(x*.18))*ends
	var width:=lerpf(3.,26.+4.*sin(x*.027),ends)
	var depth:float=[0.,.085,.13,.20,.37,.59,.76,.9,1.][row]
	var tier:float=[-.4,.035,.32,.67,.67,1.0,1.19,.57,-.24][row]
	var y:float=-2.55+rise*tier
	if row==0 or row==8:y=-3.35
	var joint:=sin(x*.21+row*.29)*(.8 if row<4 else .21)+.31*cos(x*.71-row*.53)
	return Vector3(x,y,coast-width*depth+joint)

func shore_site(x:float,tier:int)->Vector3:
	var left:=floorf((x+40.)/3.)*3.-40.
	return shore_section(left,tier).lerp(shore_section(left+3.,tier),(x-left)/3.)

func shore_height(x:float,z:float)->float:
	var front:=shore_site(x,0)
	for row in range(1,9):
		var back:=shore_site(x,row)
		if z>=back.z:
			return lerpf(front.y,back.y,clampf(inverse_lerp(front.z,back.z,z),0.,1.))
		front=back
	return front.y

func north_shore()->void:
	var stone:=SurfaceTool.new()
	var pasture:=SurfaceTool.new()
	stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	pasture.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in range(-40,227,3):
		for row in 8:
			var exposed:=row<3 or row>6
			var surface:=stone if exposed else pasture
			var a:=shore_section(x,row)
			var b:=shore_section(x+3,row)
			var c:=shore_section(x,row+1)
			var d:=shore_section(x+3,row+1)
			for v:Vector3 in [a,c,b,b,c,d]:
				var tint:=Color("#9da477").lerp(Color("#bac18f"),.47+.26*sin(v.x*.16+v.z*.09)+.21*cos(v.z*.53))
				surface.set_color(Color.WHITE if exposed else tint)
				surface.add_vertex(v)
	for surface:SurfaceTool in [stone,pasture]:
		surface.generate_normals()
		var bank:=MeshInstance3D.new()
		bank.mesh=surface.commit()
		if surface==stone:
			bank.material_override=preload("res://quarry_stone.gd").bedrock("#c9bba0",1.13)
			preload("res://quarry_stone.gd").set_waterline(bank,-2.47)
		else:
			var turf:=ShaderMaterial.new()
			turf.shader=preload("res://bay_shore_pasture.gdshader")
			turf.set_shader_parameter("aggregate",preload("res://art/lodge_gravel.jpg"))
			bank.material_override=turf
		add_child(bank)
	var cliffs:=preload("res://coastal_craft.gd").new()
	for x in [-23.,13.,17.,24.,66.,70.,76.,98.,144.,147.,151.,186.,194.]:
		var toe:=shore_site(x,1)
		var height:=maxf(2.7,shore_site(x,3).y-toe.y)
		cliffs.outcrop(self,toe+Vector3(-.8,height*.19,1.3),Vector3(6.1+1.8*cos(x),height*1.31,3.9+sin(x)),int(x)+81)
	var quarters:=art.group(self)
	var tile:=ShaderMaterial.new()
	tile.shader=preload("res://lodge_clay.gdshader")
	var footings:=preload("res://quarry_stone.gd").blocks("#c7b697","#918169")
	# Three inhabited coves and a small west landing; the headlands between
	# them remain unbuilt and the common route across the water stays clear.
	var streets:Array[PackedFloat32Array]=[
		PackedFloat32Array([-14.,-8.,-.5,5.]),
		PackedFloat32Array([37.,43.,48.,53.,60.,65.,69.]),
		PackedFloat32Array([102.,107.,113.5,118.,124.,128.,133.,139.]),
		PackedFloat32Array([163.,169.,173.,181.,186.])]
	for group in streets.size():
		for j in streets[group].size():
			var x:=streets[group][j]
			var tier:=4 if j%3!=1 else 5
			var site:=shore_site(x,tier)
			var size:=1.0+.35*(.5+.5*cos(x*.68))
			var home:=art.group(quarters,site)
			home.rotation.y=.55*sin(x*.27)
			var bottom:=site.y-.54
			for sx in [-1.7,1.7]:
				for sz in [-1.36,1.36]:
					var corner:Vector3=home.to_global(Vector3(sx*size,0.,sz*size))
					bottom=minf(bottom,shore_height(corner.x,corner.z)-.35)
			var depth:=site.y+.33-bottom
			var foundation:=art.box(home,Vector3(0.,.33-depth*.5,0.),Vector3(3.45*size,depth,2.72*size),"#b4a386")
			foundation.material_override=footings
			var house:=town.house(home,Vector3.UP*.33,size,["#efddbd","#d9b997","#e8d2ae"][j%3],tile)
			house.scale.x*=.9+.32*(.5+.5*sin(x*1.2))
			if j==1 or j==streets[group].size()-1:
				art.cypress(quarters,shore_site(x+2.7,tier),1.3+group*.13)
	for x in [15.,21.,26.,77.,81.,85.,146.,149.,193.]:
		art.cypress(quarters,shore_site(x,5),1.1+.35*sin(x*.7))
	# An open belfry marks the large central village from the bridge.
	var campanile:=art.group(quarters,shore_site(121.,6))
	var base:=art.box(campanile,Vector3.UP*1.42,Vector3(1.72,3.3,1.56),"#eadbc2")
	base.material_override=footings
	for sx in [-.67,.67]:
		for sz in [-.59,.59]:art.box(campanile,Vector3(sx,3.83,sz),Vector3(.24,1.59,.24),"#eddfc8")
	art.ball(campanile,Vector3.UP*3.65,Vector3(.7,.68,.7),"#746044",true)
	art.tile_roof(campanile,Vector3.UP*4.85,2.15,1.89,tile)
	preload("res://coastal_craft.gd").new().batch(quarters)
