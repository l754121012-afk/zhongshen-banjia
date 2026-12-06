extends RefCounted

var valley
var a:=preload("res://workshop.gd").new()
var craft:=preload("res://coastal_craft.gd").new()
var rng:=RandomNumberGenerator.new()
var chime_wheels:Array[Node3D]=[]
var wind_flags:Array[Node3D]=[]
var foglights:Array[Node3D]=[]
var fog_x:Array[float]=[]
var verge_lights:Array[OmniLight3D]=[]
const FOG_HERM:=1366.
var herm_inlay:=StandardMaterial3D.new()
var herm_voice:=AudioStreamPlayer3D.new()
var herm_wave:=-999.
var grass_wave:=ShaderMaterial.new()
var fork_cloths:Array[MeshInstance3D]=[]
var quay_canvas:=ShaderMaterial.new()
var echo_pennants:Array[Node3D]=[]
var pennant_stations:Array[float]=[]
var daughter:Node3D
var skiff_bow_lamp:Node3D
var skiff:Node3D
var red_sail_skipper:=preload("res://red_sail_skipper.gd").new()
var jar:Node3D
var mended_rim:Node3D
var clay_light:Node3D
var arch_eye:Node3D
var flock:Array[Node3D]=[]
var wings:Array[Node3D]=[]
const STRAIT:=369.
const FIELD:=169.
const HORN:=1112.

func build(v)->void:
	valley=v;rng.seed=606297
	horizon();terraces();stoneway();villages();foundry();harbor();wind_posts();listening_bend();memorial();verge_life();shore_grass();loading_alley()
func anchor(x:float,z:float,old:=false)->Node3D:return valley.site(valley.road(x,old,z))
func batch(n:Node3D,far:=310.)->void:
	craft.batch(n,far,35.)
func horizon()->void:
	for side:float in [-1.,1.]:
		preload("res://limestone_range.gd").build(valley,side)
	# The shared daylight sky draws the cloud field. Resume the authored roadside layout.
	rng.state=92204611426334711

func terraces()->void:
	preload("res://bell_orchard_plots.gd").place(valley)
	# Scenery downstream has an authored deterministic seed.
	rng.state=-87884183259693925

func plant_rows(poses:Array[Transform3D])->void:
	for variant in 3:
		var group:Array[Transform3D]=[]
		for i in range(variant,poses.size(),3):group.append(poses[i])
		preload("res://mediterranean_canopy.gd").stand(valley,preload("res://lodge_olive.gd").row_mesh(variant),group)

func arc(p:Node3D,center:Vector3,r:float,d:float)->void:
	var col:="#bba68a"
	for flank in [-1,1]:
		a.box(p,center+Vector3(0,1.55,flank*(r+.43)),Vector3(d,3.1,.86),col)
		a.box(p,center+Vector3(0,3.06,flank*(r+.43)),Vector3(d+.18,.24,1.16),"#d4c1a0")
	for j in 15:
		var az:float=(j+.5)*PI/15.;var rr:=r+.42
		var block:=a.box(p,center+Vector3(0,3.2+rr*sin(az),rr*cos(az)),Vector3(d+.05,.88,rr*PI/15.*1.1),"#c9b496" if j%3 else "#a99b86")
		block.rotation.x=PI*.5-az
	a.box(p,center+Vector3(0,4.1+r,0),Vector3(d+.28,.35,(r+.86)*2.),"#ab9374")
func stoneway()->void:
	preload("res://bell_pass_cut.gd").build(valley)
	preload("res://bell_channel_bridge.gd").build(valley)
	var ruin:=anchor(1068,-12.)
	for k in range(0,3):arc(ruin,Vector3(k*1.6,0,-k*8.55),3.42,2.2)
	batch(ruin,410.)
	# Keep the authored downstream prop and village layout deterministic.
	rng.state=8126012593993268907

func villages()->void:
	for info:Vector3 in [Vector3(49,19,4),Vector3(158,-28,3),Vector3(472,28,5),Vector3(664,-34,4),Vector3(788,27,3),Vector3(1004,-35,3),Vector3(1348,-28,3)]:
		for i in int(info.z):
			var x:=info.x+(i%3)*12.+rng.randf_range(-2.,2.);var s:=signf(info.y)
			if valley.ferry_basin and info.x==788:x-=33.
			var shore_offset:float=-23. if valley.ferry_basin and info.x==788 else info.y
			var n:=anchor(x,shore_offset+s*floori(i/3.)*12.,info.x==788)
			var width:=rng.randf_range(4.5,7.7)
			var villa:=craft.villa(n,Vector3.ZERO,width,rng.randf_range(2.8,5.2),rng.randf_range(-.3,.3),i%3)
			if valley.ferry_basin and info.x==788:
				valley.block(Vector2(n.position.x,n.position.z),width*.5)
			var floor_y:=n.global_position.y
			for sx in [-.5,.5]:
				for sz in [-.36,.36]:
					var corner:=villa.to_global(Vector3(sx*width,0.,sz*width))
					floor_y=minf(floor_y,valley.surface(Vector2(corner.x,corner.z)).y)
			var plinth_height:=n.global_position.y-floor_y+.46
			a.box(villa,Vector3(0,-plinth_height*.5,0),Vector3(width+.08,plinth_height,width*.70+.09),"#b9a687")
			if i==0:craft.plant(n,Vector3(2.8,0,3.3),int(x));a.jar(n,Vector3(-2.4,0,3.),.74,"#b36e52")
			batch(n,340.)
	for info:Vector2 in [Vector2(84,23),Vector2(632,-27),Vector2(892,18),Vector2(1468,-24)]:
		var m:=anchor(1017. if valley.ferry_basin and info.x==892 else info.x,info.y,info.x==892);a.cyl(m,Vector3.UP*3.,1.8,1.21,6.,"#d7c9a8");a.cyl(m,Vector3.UP*6.38,1.74,.12,1.1,"#a66349")
		if valley.ferry_basin and info.x==632:
			m.scale=Vector3(3.7,4.2,3.7)
			valley.block(Vector2(m.position.x,m.position.z),6.)
		var sails:=a.group(m,Vector3(-1.45,4.74,0));chime_wheels.append(sails)
		for j in 7:
			var arm:=a.group(sails);arm.rotation.x=TAU*j/7.
			a.beam(arm,Vector3.ZERO,Vector3(0,2.88,0),.047,"#815f48");a.box(arm,Vector3(0,1.76,.22),Vector3(.07,1.62,.51),"#e5d8b9")
	if valley.ferry_basin:headland_settlements()
	var shrine:=anchor(1192,19);craft.temple(shrine,Vector3.ZERO);batch(shrine,510.)

func headland_settlements()->void:
	# The port skyline climbs inland. Houses share terraces, their quay stays clear.
	for tier in 3:
		for lot in 5:
			if tier==2 and lot in [1,2,3]:continue
			var x:=1502.+lot*17.+tier*5.
			var site:=anchor(x,-22.-tier*13.)
			var width:=9.+(lot%3)*1.2
			var house:=craft.villa(site,Vector3.ZERO,width,5.4+tier*.7,-.16+.08*(lot%4),(tier+lot)%3)
			a.box(house,Vector3(0,-2.7,0),Vector3(width+.25,5.6,width*.73),"#bca27f")
			valley.block(Vector2(site.position.x,site.position.z),width*.48)
			batch(site,620.)
	port_loggia()
	# White canvas seen through the pass locates the customs quay.
	var port:Node3D=valley.stations.port
	var roadstead:=a.group(port,Vector3(-22.,valley.inlet.level-port.position.y+.65,64.))
	roadstead.rotation.y=-.46
	var ship:=preload("res://tide_art.gd").new()
	var hull:=ship.make_ferry(roadstead)
	hull.scale=Vector3(2.6,2.85,2.4)
	for panel in ship.sail.get_children():
		if panel is MeshInstance3D:panel.material_override=a.material("#eee6c9")
	var mast=a.group(hull,Vector3(-2.4,0,0))
	a.cyl(mast,Vector3.UP*3.85,.18,.095,7.7,"#78573b",10)
	var topsail=ship.sail_mesh(mast)
	topsail.position.y=1.6;topsail.scale=Vector3(1.2,1.29,1.29)
	for panel in topsail.get_children():
		if panel is MeshInstance3D:panel.material_override=a.material("#fff0cb")
	batch(roadstead,980.)
	# The fault is visible across the bay before the truck reaches its cut.
	var saddle:=anchor(942.,0.)
	for side:float in [-1.,1.]:
		var station:=942.+side*53.
		var foot:Vector2=valley.road(station,false,-48.-8.*side)
		var world_foot:Vector3=valley.surface(foot)
		var block_root:=a.group(saddle,Vector3.ZERO)
		block_root.global_position=world_foot
		block_root.rotation.y=side*.24
		var shape:=SurfaceTool.new();shape.begin(Mesh.PRIMITIVE_TRIANGLES)
		var prior:=PackedVector3Array()
		var heights:=[-.12,.22,.51,.72,1.]
		var extents:=[1.46,1.12,.98,.91,.72]
		for j in heights.size():
			var h:float=heights[j]
			var ring:=PackedVector3Array()
			for corner:Vector2 in [Vector2(-1.,-.52),Vector2(-.72,-1.),Vector2(.74,-.88),Vector2(1.,-.31),Vector2(.81,1.),Vector2(-.61,.95)]:
				var end_height:=78.+side*5.+corner.x*10.+corner.y*6.
				ring.append(Vector3(corner.x*27.*extents[j]-side*h*27.+4.*sin(corner.y*2.7+j),h*end_height,side*(corner.y*22.*extents[j]+h*16.)))
			if j>0:
				for k in ring.size():
					var n:=(k+1)%ring.size()
					var normal:=(ring[k]-prior[k]).cross(ring[n]-ring[k]).normalized()
					if normal.dot(Vector3(ring[k].x+side*h*17.,0.,ring[k].z-side*h*16.))<0.:normal=-normal
					var shade:=.78+.16*sin(k*1.9+j*.7)
					preload("res://bell_pass_cut.gd").triangle(shape,prior[k],ring[k],ring[n],normal,shade)
					preload("res://bell_pass_cut.gd").triangle(shape,prior[k],ring[n],prior[n],normal,shade)
			if j==heights.size()-1:
				for k in range(1,ring.size()-1):preload("res://bell_pass_cut.gd").triangle(shape,ring[0],ring[k],ring[k+1],Vector3.UP,.99)
			prior=ring
		var stone:=MeshInstance3D.new();stone.mesh=shape.commit()
		var finish:=ShaderMaterial.new()
		finish.shader=preload("res://bell_cutstone.gdshader")
		finish.set_shader_parameter("aggregate",preload("res://art/lodge_gravel.jpg"))
		finish.set_shader_parameter("cliff_scan",preload("res://art/limestone_scan.jpg"))
		finish.set_shader_parameter("fault",true)
		stone.material_override=finish;block_root.add_child(stone)
		valley.block(Vector2(world_foot.x,world_foot.z),24.)
		for j in 3:
			var q:=Vector2(world_foot.x+side*(16.+j*14.),world_foot.z+side*(10.+j*8.))
			if valley.road_dist(q)<29.:continue
			var talus:=a.group(valley,valley.surface(q))
			talus.rotation.z=side*(.12+j*.035)
			craft.outcrop(talus,Vector3.UP*(12.-j*2.),Vector3(47.-j*4.,49.-j*9.,35.-j*3.),560+j+int(side))
			batch(talus,900.)
	# Tilted stone cheeks follow the cut up to the listening shrine.
	for sign_:float in [-1.,1.]:
		var face:=anchor(1117.+sign_*5.,sign_*24.)
		face.rotation.x=sign_*.16
		craft.outcrop(face,Vector3.UP*11.,Vector3(28.,53.,19.),49+int(sign_))
		valley.block(Vector2(face.position.x,face.position.z),9.)
		batch(face,850.)
	# Limestone ribs break up the exposed headlands without occupying a road.
	for reef:Vector2i in [Vector2i(585,4),Vector2i(688,5),Vector2i(1028,4),Vector2i(1163,6),Vector2i(1293,3),Vector2i(1398,4)]:
		for k in reef.y:
			var x:=reef.x+k*8.+4.*sin(reef.x+k*3.5)
			var shore:float=valley.inlet.coast_z(valley,x)
			var p:=Vector2(x,shore-4.-9.*sin(k*.85))
			if valley.road_dist(p)<20.:continue
			var rock:=a.group(valley,valley.surface(p)-Vector3.UP*3.)
			craft.outcrop(rock,Vector3.ZERO,Vector3(23.+9.*sin(k),14.+6.*cos(k*1.6),17.),reef.x+k)
			batch(rock,690.)
	coastal_groves()
	for section in [[50,161,false,1.],[192,242,false,1.],[552,609,true,1.],[658,712,true,1.],[1025,1085,true,1.],[1383,1420,true,1.],[1042,1088,false,1.]]:
		descending_wall(section[0],section[1],section[2],section[3])

# A civic roof above one continuous terrace gives the port a distinct skyline.
func port_loggia()->void:
	var hall:=anchor(1545.,-56.)
	var arcade:=a.group(hall,Vector3(0,1.,6.))
	arcade.rotation.y=PI*.5
	for bay in range(-3,4):
		arc(arcade,Vector3(0,0,bay*8.15),3.55,4.4)
	a.box(hall,Vector3(0,-4.4,0),Vector3(61.,11.,17.),"#b8a185")
	a.box(hall,Vector3(0,9.65,0),Vector3(60.,1.4,17.),"#ead8b6")
	var nave:=craft.villa(hall,Vector3(0,10.3,-1.),24.,11.5,0.,1)
	nave.scale.x=1.60
	for bx in range(-2,3):
		a.box(hall,Vector3(bx*7.5,16.,7.65),Vector3(2.2,5.6,.18),"#45716c")
		a.box(hall,Vector3(bx*7.5,13.2,7.82),Vector3(2.9,.4,.44),"#bc9875")
	for side:float in [-1.,1.]:
		var tower:=a.group(hall,Vector3(side*24.,9.8,-1.))
		var height:=23. if side<0. else 16.
		a.box(tower,Vector3.UP*height*.5,Vector3(7.4,height,7.4),"#e0cba5")
		a.box(tower,Vector3.UP*height,Vector3(8.9,1.2,8.9),"#eae0c7")
		for dx:float in [-2.8,2.8]:
			for dz:float in [-2.8,2.8]:
				a.cyl(tower,Vector3(dx,height+3.,dz),.68,.76,5.8,"#f0ddb3",8)
		for y:float in [.34,.68]:
			a.box(tower,Vector3(0,height*y,3.75),Vector3(2.,3.3,.13),"#455958")
		a.box(tower,Vector3.UP*(height+5.9),Vector3(8.4,.65,8.4),"#a98b71")
		a.cyl(tower,Vector3.UP*(height+8.7),5.9,.15,5.4,"#648884",8)
	batch(hall,950.)

func descending_wall(start:int,finish:int,lower:bool,side:float)->void:
	var wall:=a.group(valley)
	var last:=Vector3.ZERO
	for x in range(start,finish+1,3):
		var p:Vector2=valley.road(x,lower)
		var tangent:Vector2=(valley.road(x+1.,lower)-valley.road(x-1.,lower)).normalized()
		var at:Vector3=valley.surface(p+tangent.orthogonal()*5.5*side)
		if x>start:
			var length:=Vector2(at.x-last.x,at.z-last.z).length()
			var mid:=at.lerp(last,.5)
			var orientation:=-atan2(at.z-last.z,at.x-last.x)
			var foundation:=a.box(wall,mid-Vector3.UP*1.24,Vector3(length+.09,2.82,1.1),"#b4a180")
			foundation.rotation.y=orientation
			foundation.rotation.z=atan2(at.y-last.y,length)
			var cap:=a.box(wall,mid+Vector3.UP*.22,Vector3(length+.08,.24,1.28),"#d7c69f")
			cap.rotation=foundation.rotation
		last=at
	batch(wall,840.)

func coastal_groves()->void:
	var seeded:=RandomNumberGenerator.new()
	seeded.seed=8503
	var citrus:Array[Transform3D]=[]
	var cypress:Array[Transform3D]=[]
	for patch:Vector4 in [Vector4(118.,-26.,74.,24.),Vector4(220.,35.,58.,23.),Vector4(520.,-45.,59.,30.),Vector4(634.,53.,61.,26.),Vector4(1038.,-54.,75.,30.),Vector4(1268.,48.,62.,34.),Vector4(1434.,-37.,46.,24.)]:
		for k in 132:
			var u:=seeded.randf_range(-1.,1.);var v:=seeded.randf_range(-1.,1.)
			if u*u+v*v>.96:continue
			var x:=patch.x+u*patch.z
			var p:Vector2=valley.road(x,false,patch.y+v*patch.w+3.*sin(u*5.))
			if valley.road_dist(p)<12. or valley.inlet.depth(valley,p)>-10. or not valley.planting_slope_ok(p):continue
			var size:=seeded.randf_range(3.9,7.0)
			var foot:Vector3=valley.surface(p)
			valley.block(p,.47)
			if k%6==0:cypress.append(Transform3D(Basis(Vector3.UP,TAU*u).scaled(Vector3(size*.54,size*1.45,size*.57)),foot))
			else:citrus.append(Transform3D(Basis(Vector3.UP,TAU*v).scaled(Vector3.ONE*size),foot))
	var canopy:=SurfaceTool.new();canopy.begin(Mesh.PRIMITIVE_TRIANGLES)
	var trees:=preload("res://mediterranean_canopy.gd")
	for k in 5:
		var angle:=k*2.4
		var crown:=Vector3(cos(angle)*.27,.61+.13*sin(angle*1.3),sin(angle)*.27)
		trees.bank(canopy,crown,Vector2(.46,.46),.47,angle,Color("#516234"),Color("#9eac52"),8)
	for k in 4:
		var angle:=k*PI*.5
		trees.face(canopy,Vector3(sin(angle)*.075,0,cos(angle)*.075),Vector3(sin(angle+1.57)*.075,0,cos(angle+1.57)*.075),Vector3(0,.72,0),Color("#755e45"))
	var finish:=StandardMaterial3D.new();finish.vertex_color_use_as_albedo=true;finish.vertex_color_is_srgb=true;finish.cull_mode=BaseMaterial3D.CULL_DISABLED
	canopy.set_material(finish);trees.stand(valley,canopy.commit(),citrus);trees.stand(valley,trees.cypress_mesh(1),cypress)
func foundry()->void:
	var yard:Node3D=valley.stations.yard
	if valley.ferry_basin:
		# The old casting hall on the inland shelf overlooks the active work yard.
		var hall:=anchor(19.,-48.)
		hall.scale=Vector3(1.52,1.48,1.4)
		hall.rotation.y=-.2
		valley.block(Vector2(hall.position.x,hall.position.z),16.)
		a.box(hall,Vector3(0,-3.,0),Vector3(25.,7.,16.),"#a77c52")
		for x:float in [-10.,10.]:
			for z:float in [-5.7,5.7]:
				a.box(hall,Vector3(x,9.,z),Vector3(2.7,19.,2.8),"#a56e49")
				a.box(hall,Vector3(x,2.1,z),Vector3(4.1,4.2,4.3),"#cbac7c")
			a.beam(hall,Vector3(x,17.8,-7.),Vector3(x,17.8,7.),.9,"#704c34")
		a.beam(hall,Vector3(-11.9,17.7,.0),Vector3(11.9,17.7,.0),1.12,"#664630")
		a.tile_roof(hall,Vector3(0,19.,0),25.,16.)
		var old_bell:=preload("res://bell_cast.gd").new()
		hall.add_child(old_bell);old_bell.position=Vector3(0,4.35,0);old_bell.scale=Vector3.ONE*8.4
		a.beam(hall,Vector3(0,15.8,0),Vector3(0,17.8,0),.34,"#674832")
		for x:float in [-12.,-3.4]:
			var stack:=anchor(x,-31.-.5*x)
			valley.block(Vector2(stack.position.x,stack.position.z),3.0)
			a.box(stack,Vector3.UP*3.,Vector3(5.8,7.,5.8),"#8f6045")
			var h:=24. if x< -8. else 16.
			a.cyl(stack,Vector3.UP*(6.+h*.5),2.45,1.70,h,"#9f694c",12)
			for fraction:float in [.28,.70,1.]:
				var r:=lerpf(2.45,1.70,fraction)+.17
				a.cyl(stack,Vector3.UP*(6.+h*fraction),r,r,.70,"#69503e",12)
			batch(stack,890.)
	var workshop:=a.group(yard);var back:=Vector3(-5,0,-10)
	var lining:=a.box(workshop,back+Vector3(0,.30,-.12),Vector3(6.5,.6,1.8),"#a98a67");lining.material_override=craft.mineral("#b8a083","#8e7661")
	for k in [0,2]:
		var at:=back+Vector3(-2.38+k*2.25,.6,0.)
		a.cyl(workshop,at+Vector3.UP*.44,.59,.52,.88,"#75614e")
		a.ring(workshop,at+Vector3.UP*.88,.51,.042,"#c19e63")
		a.cyl(workshop,at+Vector3.UP*.89,.43,.43,.018,"#553d31")
	for i in 8:
		var p:=Vector3(-8.8+i*.45,.2,-7.9);a.cyl(workshop,p,.2,.25,.38,"#9c7c52")
	for z in [-10.,-7.,-3.,1.]:
		var wall:=a.box(workshop,Vector3(-9.,.65,z),Vector3(.72,1.3,3.),"#bea787");wall.material_override=craft.mineral("#bea787","#8d7863")
	batch(workshop,210.)
	# The wings printed on the lading seal flank the foundry gate.
	for z in [-6.52,-3.48]:
		a.ring(yard,Vector3(-.5,3.45,z),.29,.045,"#ad945f").rotation.x=PI*.5

func harbor()->void:
	var port:Node3D=valley.stations.port;var docks:=a.group(port)
	preload("res://white_sail_waterfront.gd").new().build(port,valley)
	for side in [-1.,1.]:
		for k in 5:
			var x:float=side*(6.+k*2.2);a.cyl(docks,Vector3(x,-.16,16.6),.17,.19,2.55,"#796451")
			a.ring(docks,Vector3(x,.85,16.6),.195,.029,"#bba27b")
	for k in 4:
		craft.barrel(docks,Vector3(-5.-k%2*1.3,0.,11.+k/2),.78);a.crate(docks,Vector3(4.+k*.88,.18,12.),.83)
	# Keep the flexible canopy out of the static dock batch.
	var canvas:=MeshInstance3D.new()
	var cloth:=PlaneMesh.new()
	cloth.size=Vector2(4.20,2.12)
	cloth.subdivide_width=26
	cloth.subdivide_depth=13
	canvas.mesh=cloth
	quay_canvas.shader=preload("res://port_suncloth.gdshader")
	canvas.material_override=quay_canvas
	port.add_child(canvas)
	var shade_origin:=Vector3(-8.4,0.,-6.95)
	canvas.position=shade_origin+Vector3.UP*3.3
	canvas.custom_aabb=AABB(Vector3(-2.19,-1.1,-.12),Vector3(4.38,1.6,2.2))
	canvas.visibility_range_end=120.
	for side in [-1.,1.]:
		a.beam(docks,shade_origin+Vector3(side*2.,1.45,.20),shade_origin+Vector3(side*2.,2.88,1.79),.045,"#776852")
	for side in [-1,1]:a.beam(docks,shade_origin+Vector3(side*2,0,.2),shade_origin+Vector3(side*2,3.35,.2),.077,"#866c4e")
	batch(docks,235.)
	daughter=a.courier(port,true);daughter.position=Vector3(-4,0,10.4);daughter.rotation.y=-PI*.6
	preload("res://bell_household.gd").new().dress(daughter)
	skiff=a.group(port,Vector3(36,-.74,48))
	var family:=preload("res://family_skiff.gd").new()
	family.build(skiff);skiff_bow_lamp=family.sign
	var passenger:=a.courier(skiff,true)
	red_sail_skipper.dress(passenger)
	passenger.position=Vector3(-.85,.32,.03);passenger.scale=Vector3.ONE*.90
	skiff.hide()

func wind_posts()->void:
	# Two material trails continue down opposite sides of the fork.
	for station:float in [511.,531.,552.,579.,612.]:
		var high:=anchor(station,-5.65)
		a.cyl(high,Vector3.UP*.46,.37,.30,.94,"#b4a998",8)
		a.cyl(high,Vector3.UP*1.02,.34,.30,.20,"#f2e7c5",8)
		a.cyl(high,Vector3.UP*1.27,.29,.21,.32,"#b9ac91",8)
		if station==511.:continue
		var low:=anchor(station,5.9,true)
		var mast:=a.group(low);mast.rotation.y=-.35
		a.beam(mast,Vector3.ZERO,Vector3.UP*3.3,.067,"#8b6d4d")
		var cloth:=fork_panel(mast)
		fork_cloths.append(cloth)
	for info:Vector2 in [Vector2(140,5.9),Vector2(296,-6.8),Vector2(495,7.4),Vector2(524,6.5),Vector2(579,7.),Vector2(652,-6.),Vector2(708,-6.),Vector2(808,-7.),Vector2(880,-6.6),Vector2(980,6.7),Vector2(1120,7.),Vector2(1276,-7.)]:
		var p:=anchor(info.x,info.y,info.y>0.)
		a.beam(p,Vector3.ZERO,Vector3.UP*3.54,.073,"#826945")
		var arm:=a.group(p,Vector3.UP*3.28);wind_flags.append(arm)
		for j in 3:
			var strip:=a.box(arm,Vector3(.47+j*.44,-.10-j*.075,0),Vector3(.52,.48-.105*j,.045),"#b76040" if info.y>0 else "#587b83");strip.rotation.z=-.09*j
	# A soft scattering halo keeps distant lanterns distinguishable from roadside stone.
	var haze_texture:=GradientTexture2D.new()
	haze_texture.width=96;haze_texture.height=96
	haze_texture.fill=GradientTexture2D.FILL_RADIAL
	haze_texture.fill_from=Vector2(.5,.5);haze_texture.fill_to=Vector2(1.,.5)
	var stop:=Gradient.new()
	stop.offsets=PackedFloat32Array([0.,.12,.32,.64,1.])
	stop.colors=PackedColorArray([Color(1.,.92,.66,.88),Color(1.,.76,.39,.60),Color(1.,.66,.28,.26),Color(.98,.59,.21,.07),Color(.94,.51,.18,0.)])
	haze_texture.gradient=stop
	var lantern_stations:=PackedVector2Array()
	for x in range(1232,1580,19):lantern_stations.append(Vector2(x,0.))
	if valley.ferry_basin:
		for x in range(1239,1437,24):lantern_stations.append(Vector2(x,1.))
	for station in lantern_stations:
		var x:=station.x
		var lower:=station.y>0.
		var p:=anchor(x,5.6,lower)
		a.cyl(p,Vector3.UP*.72,.35,.25,1.45,"#a59172");a.cyl(p,Vector3.UP*1.55,.23,.42,.35,"#766649")
		a.cyl(p,Vector3.UP*1.81,.29,.37,.12,"#bb8a55",10)
		for side in [-1.,1.]:
			a.beam(p,Vector3(side*.32,1.82,0),Vector3(side*.24,2.36,0),.037,"#8e704e")
		a.cyl(p,Vector3.UP*2.39,.08,.38,.20,"#92744d",10)
		var lamp:=a.ball(p,Vector3.UP*2.08,Vector3(.68,1.0,.68),"#ffe8a3",true)
		var emit:=StandardMaterial3D.new();emit.albedo_color=Color("#efbd77");emit.emission_enabled=true;emit.emission=Color("#ffc883");emit.emission_energy_multiplier=2.2;lamp.material_override=emit;lamp.hide();foglights.append(lamp);fog_x.append(float(x))
		var halo:=Sprite3D.new()
		lamp.add_child(halo);halo.texture=haze_texture;halo.pixel_size=.105
		halo.billboard=BaseMaterial3D.BILLBOARD_ENABLED;halo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var pool:=OmniLight3D.new()
		p.add_child(pool);pool.position=Vector3(-.3,1.95,-.35)
		pool.light_color=Color("#ffbd74");pool.light_energy=3.35;pool.omni_range=8.4;pool.hide()
		verge_lights.append(pool)
		if fog_x.size()%3==1:
			var tangent:Vector2=valley.road(x+8.,lower)-valley.road(x,lower)
			var mast:=a.group(p,Vector3.UP*2.58);mast.rotation.y=-tangent.angle()
			a.beam(mast,Vector3.DOWN*.26,Vector3.UP*.20,.038,"#856b49")
			var ribbon:=a.group(mast,Vector3.UP*.12)
			for strip in 4:
				var cloth:=a.box(ribbon,Vector3(.23+strip*.43,-.045*strip*strip,0),Vector3(.48,.27-strip*.03,.04),"#eed8a1" if strip!=2 else "#bf7650")
				cloth.rotation.z=-.13*strip
			echo_pennants.append(ribbon);pennant_stations.append(x)
func listening_bend()->void:
	var site:=anchor(FOG_HERM,-12.)
	herm_inlay.albedo_color=Color("#9b895e");herm_inlay.metallic=.49;herm_inlay.roughness=.58
	herm_inlay.emission_enabled=true;herm_inlay.emission=Color("#ffc270");herm_inlay.emission_energy_multiplier=0.
	var statue:=preload("res://listening_herm.gd").new().build(site,Vector3.ZERO,-.98,2.5,herm_inlay)
	site.add_child(herm_voice);herm_voice.position=statue.position+Vector3.UP*7.6
	herm_voice.stream=preload("res://audio/clay_answer.wav");herm_voice.pitch_scale=.73;herm_voice.unit_size=22.;herm_voice.max_distance=112.;herm_voice.volume_db=-4.5
	for i in 4:
		var base:=a.box(site,Vector3(1.8+i*.29,.06-i*.055,.56),Vector3(1.02,.26,2.9-i*.18),"#ad997b")
		base.rotation.y=-.17
	valley.block(valley.road(FOG_HERM,false,-12.),2.3)

func fork_panel(mast:Node3D)->MeshInstance3D:
	var cloth:=MeshInstance3D.new()
	var surface:=SurfaceTool.new();surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 6:
		for corner:Vector2 in [Vector2(0,0),Vector2(1,1),Vector2(1,0),Vector2(0,0),Vector2(0,1),Vector2(1,1)]:
			var u:float=(j+corner.x)/6.
			surface.set_color(Color("#e8d4a6") if j==1 else Color("#ac4a38"))
			surface.add_vertex(Vector3(2.1*u,-.61*corner.y*(1.-.69*u)-.14*u,sin(u*TAU)*.17))
	surface.generate_normals();cloth.mesh=surface.commit()
	var dye:=StandardMaterial3D.new()
	dye.vertex_color_use_as_albedo=true;dye.vertex_color_is_srgb=true;dye.cull_mode=BaseMaterial3D.CULL_DISABLED
	cloth.material_override=dye;mast.add_child(cloth);cloth.position.y=3.24
	return cloth

func memorial()->void:
	var altar:=anchor(HORN,6.6);craft.outcrop(altar,Vector3(1.24,.14,-1.73),Vector3(3.8,1.73,2.4),88)
	a.cyl(altar,Vector3(0,-.25,-.4),1.63,1.75,.55,"#a2977c",14)
	for i in 4:
		var stone:=a.box(altar,Vector3(-1.04-i*.48,-.055,1.09+i*.16),Vector3(.70,.13,.51),"#baa88a");stone.rotation.y=.16*i
	var plinth:=a.box(altar,Vector3(0,.6,-.5),Vector3(1.7,1.2,1.3),"#ada48d")
	plinth.material_override=craft.mineral("#c7b590","#98846c")
	var relic:=preload("res://bell_relic.gd").new()
	jar=relic.make_horn(altar);jar.position=Vector3(0,2.03,-.45);jar.rotation=Vector3(-.24,-.30,-.08)
	mended_rim=relic.shard(jar);mended_rim.hide()
	for side in [-1.,1.]:a.beam(altar,Vector3(side*.56,1.18,-.52),Vector3(side*.40,1.70,-.46),.061,"#a68a60")
	for i in 5:
		var px:float=(-1.58-i*.25) if i<3 else (1.45+(i-3)*.38)
		var h:=.86+i*.12
		var tube:=a.cyl(altar,Vector3(px,h*.5,-.66),.15,.21,h,"#ba8962");tube.rotation.z=-.31+.15*i
		a.cyl(altar,Vector3(px-sin(tube.rotation.z)*h*.5,h-.01,-.66),.16,.16,.02,"#6a5347")
	clay_light=a.ring(altar,Vector3(0,2.1,-.5),.53,.028,"#ffdfa4");clay_light.hide()

func animate(t:float,p:Vector2,foghorn:float,blessed:bool,echo_age:=10.,echo_start:=-999.)->void:
	var wave_front:=echo_start+maxf(0.,echo_age-.22)*108. if echo_start>0. and echo_age<2.35 else -999.
	grass_wave.set_shader_parameter("wave_front",wave_front)
	var traveled:=wave_front-FOG_HERM
	var resonance:float=smoothstep(-2.,3.,traveled)*(1.-smoothstep(14.,89.,traveled)) if echo_start<=FOG_HERM else 0.
	herm_inlay.emission_energy_multiplier=resonance*(2.9 if blessed else 1.85)
	if herm_wave<FOG_HERM and wave_front>=FOG_HERM and echo_start<FOG_HERM:
		herm_voice.play()
	herm_wave=wave_front
	grass_wave.set_shader_parameter("wave_strength",1.-smoothstep(1.95,2.35,echo_age))
	for n in chime_wheels:n.rotation.x=t*.54
	for i in fork_cloths.size():
		fork_cloths[i].rotation.y=.34*sin(t*2.4-i*.93)
		fork_cloths[i].rotation.x=.15*sin(t*3.1-i)
	for i in wind_flags.size():wind_flags[i].rotation.y=.34*sin(t*2.2+i)+.23*sin(t*3.7+i*.3)
	for i in fog_x.size():
		var lit:bool=fog_x[i]<foghorn and fog_x[i]>foghorn-235.
		foglights[i].visible=lit
		verge_lights[i].visible=lit and absf(p.x-fog_x[i])<40.
		if lit:
			var behind:float=wave_front-fog_x[i]
			var crest:float=(1.-smoothstep(0.,24.,behind)) if behind>=0. and echo_start<=fog_x[i] else 0.
			foglights[i].scale=Vector3(.52,.65,.52)*(1.+.52*crest+.06*sin(t*4.+i))
	for i in echo_pennants.size():
		var past:float=wave_front-pennant_stations[i]
		var ringing:=smoothstep(-8.,8.,past)*(1.-smoothstep(30.,95.,past))
		var ribbon:=echo_pennants[i]
		ribbon.rotation.z=lerpf(-.95,-.04,ringing)+sin(t*5.+i)*(.035+.13*ringing)
	clay_light.visible=blessed;clay_light.rotation.y=t;mended_rim.visible=blessed



func verge_life()->void:
	var olives:Array[Transform3D]=[]
	var oaks:Array[Transform3D]=[]
	var patterns:Dictionary={}
	for name in ["plant_bushDetailed","grass_large","flower_redA","flower_purpleA","flower_yellowB","rock_smallB"]:
		patterns[name]=[]
	for x in range(30,int(valley.END)-40,4):
		if (x-30)%144==0:
			roadside_stand(olives,oaks)
		var side:=1. if rng.randf()>.5 else -1.
		var old:bool=side>0. and x>valley.FORK and x<valley.JOIN
		var place:Vector2=valley.road(x+rng.randf_range(-1.6,1.6),old,side*rng.randf_range(5.5,10.2))
		var pack:="grass_large"
		if valley.region(x) in [1,3] and rng.randf()>.4:pack="rock_smallB"
		elif sin(x*.043)>.36:pack="flower_redA" if x<560 else ("flower_purpleA" if x<1080 else "flower_yellowB")
		elif rng.randf()>.78:pack="plant_bushDetailed"
		var h:=rng.randf_range(.33,.82) if pack!="plant_bushDetailed" else rng.randf_range(.9,1.5)
		for j in 3:
			var patch:=place+Vector2(rng.randf_range(-1.5,1.5),rng.randf_range(-1.7,1.7))
			if patch.x>1515. and patch.y>valley.center(patch.x)+4.5:continue
			if valley.ferry_reserve(patch):continue
			patterns[pack].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*h),valley.surface(patch)))
		if x%3==0:
			var tree_x:float=x+rng.randf_range(-3.,3.);var p:Vector2=valley.road(tree_x,old,side*rng.randf_range(11.,37.))
			if absf(x-valley.CAMP)<20. or absf(x-valley.WATCH)<21.:continue
			var small:bool=valley.region(x)==3 or rng.randf()<.22
			var height:=rng.randf_range(3.25,6.3)
			var angle:=rng.randf()*TAU
			var pose:=Transform3D(Basis(Vector3.UP,angle).scaled(Vector3.ONE*height*.51),valley.surface(p))
			if not valley.dry_bank(pose.origin):continue
			if valley.ferry_reserve(p):continue
			if small or (tree_x>385. and tree_x<477.):olives.append(pose)
			else:oaks.append(pose)
	roadside_stand(olives,oaks)
	for key:String in patterns:
		if key=="rock_smallB":
			# These kit rocks have opaque flat dirt bases; use the same chipped
			# limestone as the surrounding road cut, seated into its actual slope.
			var ledge:Array[Transform3D]=[]
			for pose:Transform3D in patterns[key]:
				var size:=pose.basis.get_scale().x
				var rock_pose:=pose.scaled_local(Vector3(1.86,.93,1.44))
				rock_pose.origin.y+=size*.10
				ledge.append(rock_pose)
			valley.scatter(preload("res://quarry_stone.gd").fieldstone(),ledge,"#a39b84",preload("res://quarry_stone.gd").bedrock("#aa9b7c",.37))
			continue
		var source:=a.prop(valley,"garden/"+key,Vector3.ZERO,1.)
		for node:MeshInstance3D in source.find_children("*","MeshInstance3D",true,false):
			# Copy overrides into the shared mesh resource once for this species.
			var model:=node.mesh.duplicate() as Mesh
			for j in model.get_surface_count():
				var mat:=node.get_surface_override_material(j)
				if mat:
					model.surface_set_material(j,mat)
			var arr:MultiMesh=MultiMesh.new();arr.transform_format=MultiMesh.TRANSFORM_3D;arr.mesh=model;arr.instance_count=patterns[key].size()
			var local:=source.global_transform.affine_inverse()*node.global_transform
			for j in arr.instance_count:arr.set_instance_transform(j,patterns[key][j]*local)
			var n:=MultiMeshInstance3D.new();n.multimesh=arr;valley.add_child(n)
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		source.free()

func roadside_stand(olives:Array[Transform3D],oaks:Array[Transform3D])->void:
	plant_rows(olives)
	for variant in 3:
		var group:Array[Transform3D]=[]
		for i in range(variant,oaks.size(),3):group.append(oaks[i])
		preload("res://mediterranean_canopy.gd").stand(valley,preload("res://lodge_olive.gd").holm_oak(variant),group)
	olives.clear()
	oaks.clear()

func shore_grass()->void:
	# One small clump is instanced in windrows on the sea road and on the exposed ridge.
	var transforms:Array[Transform3D]=[]
	var grass_rng:=RandomNumberGenerator.new();grass_rng.seed=53117
	for span:Vector2i in [Vector2i(515,649),Vector2i(1230,1548)]:
		for x in range(span.x,span.y,2):
			for side:float in [-1.,1.]:
				var density:=.52+.32*sin(x*.09+side)+.10*cos(x*.19)
				if grass_rng.randf()>density:continue
				for cluster in grass_rng.randi_range(2,5):
					var sx:float=x+grass_rng.randf_range(-1.3,1.3)
					var width:=grass_rng.randf_range(4.8,11.8)
					if (sx<650. or sx>1513.) and side>0.:continue
					var foot:Vector2=valley.road(sx,false,width*side)
					var angle:float=(valley.road(sx+1.)-valley.road(sx)).angle()
					var scale:=grass_rng.randf_range(.70,1.35)
					var basis:=Basis(Vector3.UP,-angle+grass_rng.randf_range(-.3,.3)).scaled(Vector3.ONE*scale)
					transforms.append(Transform3D(basis,valley.surface(foot)-Vector3.UP*.04))
	grass_wave.shader=preload("res://bell_shore_grass.gdshader")
	preload("res://coastal_sward.gd").place(valley,transforms,grass_wave)
	for span:Vector2i in [Vector2i(33,168),Vector2i(194,346),Vector2i(367,477)]:
		var route:=PackedVector2Array()
		for x in range(span.x,span.y,4):route.append(valley.road(x))
		preload("res://coastal_sward.gd").verge(valley,route,4.7,span.x,grass_wave)

func loading_alley()->void:
	var yard:Node3D=valley.stations.yard;var root:=a.group(yard)
	for span:Vector2 in [Vector2(-11.7,-6.75),Vector2(-3.25,5.7)]:
		var mid:=(span.x+span.y)*.5
		var wall:=a.box(root,Vector3(-.5,.53,mid),Vector3(.49,1.06,span.y-span.x),"#b09e7f");wall.material_override=craft.mineral("#c6b38f","#8e8067")
		a.box(root,Vector3(-.5,1.12,mid),Vector3(.65,.15,span.y-span.x+.05),"#cca982")
	for j in 15:
		var u:float=j/14.;var slat:=a.box(root,Vector3(1.04+u*3.45,.09+u*1.06,0),Vector3(.239,.11,2.35),"#ae8763" if j%3 else "#b59368");slat.rotation.z=.30
	for z in [-.91,.91]:a.beam(root,Vector3(.89,.02,z),Vector3(4.6,1.1,z),.1,"#805f49")
	batch(root,130.)


