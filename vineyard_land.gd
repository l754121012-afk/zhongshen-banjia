extends Node3D

const Art=preload("res://workshop.gd")
var art=Art.new()
var spring_bridge:=false
var town=preload("res://district.gd").new()
var solids: Array[Rect2]=[]
const CELLAR:=Vector2(-6,2)
const STEPS:=Vector2(183,-4)
const SIDE:=Vector2(190,4)
const MARKET:=Vector2(175,5)
const LODGE:=Vector2(3,9)
const GROVE:=Vector2(36,8)
const BRIDGE_Z:=-2.0
const CANAL_PARK:=Vector2(116,20)

func canal_lane_distance(p:Vector2)->float:
	var west:=Geometry2D.get_closest_point_to_segment(p,Vector2(102,-1),Vector2(110,19))
	var east:=Geometry2D.get_closest_point_to_segment(p,Vector2(122,19),Vector2(136,0))
	var court:=Vector2(clampf(p.x,110.,122.),clampf(p.y,17.,22.))
	return minf(p.distance_to(court),minf(p.distance_to(east),p.distance_to(west)))

func lane_distance(p:Vector2)->float:
	var gap:=absf(p.y-path_z(p.x))
	if p.x>98. and p.x<141. and p.y> -6. and p.y<28.:
		return minf(gap,canal_lane_distance(p))
	return gap

func path_z(x:float)->float:
	if x>=42 and x<=142:
		var knots:=[Vector2(42,-2),Vector2(67,10),Vector2(94,-10),Vector2(119,10),Vector2(142,-2)]
		for i in range(1,knots.size()):
			var b:Vector2=knots[i]
			if x<=b.x:
				var a:Vector2=knots[i-1]
				return lerpf(a.y,b.y,smoothstep(a.x,b.x,x))
	return lerpf(1.5,-8.0,smoothstep(5,24,x))+6.0*smoothstep(29,45,x)

func coast_edge(x:float)->float:
	return 19.+27.*smoothstep(43.,66.,x)*(1.-smoothstep(108.,137.,x))

func cove_path(x:float)->float:
	return 12.+(coast_edge(x)-19.)*.83+sin(x*.14)*1.8

func ground(p:Vector2)->float:
	var height:=natural_ground(p)
	if p.x>100. and p.x<135. and p.y>8. and p.y<34.:
		var bench:=Vector2(clampf(p.x,108.,123.),clampf(p.y,17.,27.))
		return lerpf(height,2.65,1.-smoothstep(1.,7.,p.distance_to(bench)))
	return height

func natural_ground(p:Vector2)->float:
	var x:=p.x
	var z:=p.y
	if z>15. and coast_edge(x)>19.01:
		var coast_blend:=smoothstep(15.,25.,z)
		var inland:=natural_ground(Vector2(x,15.))
		var shelf:=-.3+.44*sin(x*.095)+.27*cos(z*.31)
		return lerpf(inland,shelf,coast_blend)
	if x>=146 and x<=160:
		if spring_bridge and absf(z-3.5)<=2.45:return 0.
		if p.y>5.5: return sin(PI*(x-146)/14)*(-0.90+0.13*cos((x-146)*2.3))
		return 0.66*sin(PI*(x-146)/14)+0.19*exp(-pow((z+3.5)/0.50,2))*sin(PI*(x-146)/14)
	if x>42 and x<142:
		var blend:=smoothstep(42,53,x)*(1.0-smoothstep(131,142,x))
		var crest:=1.9+1.5*sin((x-50)*0.084)+0.18*z
		var rut:=smoothstep(2.2,5.8,absf(z-path_z(x)))
		return blend*(crest+rut*0.26*sin(x*1.46+z*0.65))
	var hill:=smoothstep(6,24,x)*(1.0-smoothstep(27,44,x))
	return hill*(3.0+0.22*sin(x*0.8))*smoothstep(-6,5,z)*(1.0-smoothstep(10,19,z))

func surface(p:Vector2)->Vector3:
	return Vector3(p.x,ground(p),p.y)

func valid(p:Vector2,on_foot:=false)->bool:
	var west_edge:=-15.95 if on_foot else -12.0
	if p.x<west_edge or p.x>199 or p.y< -16.5 or p.y>coast_edge(p.x)-2.5: return false
	if p.x>145.8 and p.x<160.2 and absf(p.y-BRIDGE_Z)>2.55 and absf(p.y-9)>2.35 and not (spring_bridge and absf(p.y-3.5)<=2.4): return false
	for rect in solids:
		if rect.has_point(p): return false
	return true

func obstacles(p:Vector2,h:Vector2)->void:
	solids.append(Rect2(p-h,2*h))

func sign_at(p:Vector2, words:String)->void:
	var n:=art.group(self,surface(p))
	art.cyl(n,Vector3.UP*1.05,0.09,0.08,2.1,Art.WOOD)
	var board:=art.group(n,Vector3.UP*1.95)
	board.rotation.y=-1.26
	art.box(board,Vector3.ZERO,Vector3(2.65,0.70,0.15),Art.TEAL)
	town.sign_text(board,words,Vector3(0,0,0.10),0.008)

func lodge_turn_sign()->void:
	var post:=art.group(self,surface(Vector2(9,-5)))
	art.cyl(post,Vector3.UP*1.05,.115,.095,2.1,Art.WOOD)
	var plank:=art.group(post,Vector3.UP*1.87)
	plank.rotation.y=PI*.34
	art.box(plank,Vector3.ZERO,Vector3(2.8,.80,.15),"#80583c")
	for side in [-1,1]:
		var face:=art.group(plank,Vector3(0,0,.085*side))
		if side<0:face.rotation.y=PI
		art.box(face,Vector3.ZERO,Vector3(2.68,.69,.035),"#325f65")
		town.sign_text(face,"月桂客舍",Vector3(.25*side,0,.04),.0074)
		for rise in [-1,1]:
			var stripe:=art.box(face,Vector3(-1.04*side,rise*.083,.042),Vector3(.30,.066,.026),"#f4d389")
			stripe.rotation.z=rise*side*.62

func build_land(start:int,end:int)->void:
	var surf:=SurfaceTool.new()
	surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in range(start,end):
		for z in range(-19,ceili(maxf(coast_edge(x),coast_edge(x+1)))):
			for uv:Vector2i in [Vector2i.ZERO,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.RIGHT,Vector2i.ONE,Vector2i.DOWN]:
				var p:=Vector2(x+uv.x,z+uv.y)
				p.y=minf(p.y,coast_edge(p.x))
				var shore:=absf(p.y)/(coast_edge(p.x) if p.y>0. else 19.)
				var color:=Color("#92aa63").lerp(Color("#bcc583"),0.45+0.25*sin(p.x*0.48+p.y*0.7))
				var trail:=1.0-smoothstep(1.6,3.15,lane_distance(p))
				if coast_edge(p.x)>19.2:trail=maxf(trail,1.-smoothstep(1.55,3.45,absf(p.y-cove_path(p.x))))
				if p.x<5 or p.x>166: trail=maxf(trail,1-smoothstep(8.0,13.0,absf(p.y)))
				color=color.lerp(Color("#cdbb91"),trail)
				surf.set_color(color)
				var coast_gap:=p.y-cove_path(p.x) if coast_edge(p.x)>19.2 else 60.
				surf.set_uv(Vector2(p.y-path_z(p.x),coast_gap))
				surf.set_uv2(Vector2(minf(lane_distance(p),absf(coast_gap)),trail))
				var dx:=ground(p+Vector2.RIGHT*0.5)-ground(p-Vector2.RIGHT*0.5)
				var dz:=ground(p+Vector2.DOWN*0.5)-ground(p-Vector2.DOWN*0.5)
				surf.set_normal(Vector3(-dx,1,-dz).normalized())
				surf.add_vertex(surface(p)-Vector3.UP*smoothstep(0.90,1,shore)*1.8)
	var n:=MeshInstance3D.new()
	n.mesh=surf.commit()
	var shoulder:=ShaderMaterial.new()
	shoulder.shader=preload("res://lodge_verge_ground.gdshader") if start<40 else preload("res://vineyard_trail.gdshader")
	shoulder.set_shader_parameter("aggregate",preload("res://art/lodge_gravel.jpg"))
	shoulder.set_shader_parameter("hillside_scrub",preload("res://art/hillside_scrub.jpg"))
	n.material_override=shoulder
	add_child(n)


# Match the rendered edge of the driving surface, including its shore dip.
# The undercut and its submerged toe form one continuous three-dimensional bank.
func shore_profile(p:Vector2, outward:Vector2)->PackedVector3Array:
	var edge_fraction:=absf(p.y)/(coast_edge(p.x) if p.y>0. else 19.)
	var rim:=ground(p)-smoothstep(.90,1.,edge_fraction)*1.8
	var toe:=minf(-3.35,rim-.95)
	var drift:=sin(p.x*.28+p.y*.17)*.25+cos(p.x*.67-p.y*.35)*.12
	var mid:=lerpf(rim,toe,.43)
	var ledge:=p+outward*(.52+drift)
	var foot:=p+outward*(1.02+drift)
	return PackedVector3Array([Vector3(p.x,rim,p.y),Vector3(ledge.x,mid,ledge.y),Vector3(foot.x,toe,foot.y)])

func stitch_bank(mesh:SurfaceTool,p:Vector2,q:Vector2,outward:Vector2)->void:
	var a:=shore_profile(p,outward)
	var b:=shore_profile(q,outward)
	for row in 2:
		var v:=PackedVector3Array([a[row],b[row],a[row+1],a[row+1],b[row],b[row+1]])
		for first in [0,3]:
			var normal:Vector3=(v[first+1]-v[first]).cross(v[first+2]-v[first]).normalized()
			if normal.x*outward.x+normal.z*outward.y<0.:normal=-normal
			for i in range(first,first+3):
				mesh.set_normal(normal)
				mesh.set_color(Color.WHITE)
				mesh.add_vertex(v[i])

func build_shores()->void:
	var mesh:=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for limits:Vector2i in [Vector2i(-16,146),Vector2i(160,204)]:
		for x in range(limits.x,limits.y):
			stitch_bank(mesh,Vector2(x,-19.),Vector2(x+1,-19.),Vector2.UP)
			stitch_bank(mesh,Vector2(x,coast_edge(x)),Vector2(x+1,coast_edge(x+1)),Vector2.DOWN)
		for x in [limits.x,limits.y]:
			var shore:=coast_edge(x)
			for z in range(-19,ceili(shore)):
				stitch_bank(mesh,Vector2(x,z),Vector2(x,minf(z+1,shore)),Vector2.LEFT if x==limits.x else Vector2.RIGHT)
	var banks:=MeshInstance3D.new()
	banks.mesh=mesh.commit()
	banks.material_override=preload("res://quarry_stone.gd").bedrock("#c4b69c",.67)
	preload("res://quarry_stone.gd").set_waterline(banks,-2.47)
	add_child(banks)
func _ready()->void:
	var water:=art.box(self,Vector3(94,-2.6,0),Vector3(450,0.25,210),"#65a8ad")
	var wave:=ShaderMaterial.new()
	wave.shader=preload("res://coast.gdshader")
	wave.set_shader_parameter("west_bay",true)
	water.material_override=wave
	# Irrigated olive terraces on the far bank frame the aqueduct through its arches.
	var terraces=preload("res://cultivated_bank.gd")
	terraces.terrain(self,Vector3(125,-2.7,75),Vector3(27,10.1,17),4,true)
	terraces.terrain(self,Vector3(71,-2.7,85),Vector3(23,8.4,14),9,false)
	build_land(-16,40)
	build_land(40,146)
	build_land(160,204)
	build_shores()
	# Leave the hand-planted inn courtyard and canal parking apron open.
	for span:Vector2i in [Vector2i(17,39),Vector2i(44,100),Vector2i(127,143)]:
		var route:=PackedVector2Array()
		for x in range(span.x,span.y,2):route.append(Vector2(x,path_z(x)))
		preload("res://coastal_sward.gd").verge(self,route,3.0,span.x)
	var banks:=PackedVector2Array()
	for x in range(108,128,2):banks.append(Vector2(x,29.0))
	preload("res://coastal_sward.gd").verge(self,banks,1.2,744)
	for x in range(-16,205,3):
		if x>145 and x<161: continue
		if x%5==0 or x%4==0 or (x>=-13 and x<=32):continue
		for side in [-1.,1.]:
			var width:=coast_edge(x) if side>0. else 19.
			var inset:=2.65+.8*cos(x*.38+side*.9)
			var p:=Vector2(x,side*(width-inset))
			var sink:=smoothstep(.90,1.,absf(p.y)/width)*1.8
			var footing:=surface(p)-Vector3.UP*(sink+.13)
			art.cypress(self,footing,.95+.15*abs(x%4))
	# A low causeway joins the two banks beside the old bridge.
	for i in 14:
		var x:=146.5+i
		var y:=ground(Vector2(x,9))
		var slab:=art.box(self,Vector3(x,y-0.26,9),Vector3(1.04,0.52,6.45),"#b7b39b" if i%3 else "#9f9f8d")
		slab.rotation.z=atan(ground(Vector2(x+0.45,9))-ground(Vector2(x-0.45,9)))
		if i%3==0:
			for side in [-1,1]:
				var foot:=Vector3(x,y-0.38,9+side*3.19)
				art.cyl(self,foot+Vector3.UP*0.56,0.12,0.10,1.1,Art.WOOD)
				art.ball(self,foot+Vector3.UP*1.17,Vector3(0.29,0.35,0.29),Art.GOLD)
	sign_at(Vector2(143,12),"低潮石堤")
	sign_at(Vector2(163,12),"低潮石堤")
	for i in 14:
		var x:=146.5+i
		var deck:=art.box(self,Vector3(x,ground(Vector2(x,-2))-0.26,-2),Vector3(1.07,0.52,7.7),"#c8b597")
		deck.rotation.z=atan(ground(Vector2(x+0.5,-2))-ground(Vector2(x-0.5,-2)))
		for side in [-1,1]:
			art.box(self,Vector3(x,deck.position.y+0.52,-2+3.84*side),Vector3(1.01,0.72,0.38),"#d6c3a5")
		var rut:=art.box(self,Vector3(x,ground(Vector2(x,-3.5))+0.012,-3.5),Vector3(1.06,0.06,0.58),"#aa967b")
		rut.rotation.z=deck.rotation.z
		if i%5==1: art.box(self,Vector3(x,-1.45,-2),Vector3(1.12,3.65,7.5),"#aa9176")
	var tiles:=ShaderMaterial.new()
	tiles.shader=preload("res://lodge_clay.gdshader")
	var lime:=preload("res://harbour_materials.gd").sample(0,"#e3d6b8",3.5,true,.43)
	var cellar:Node3D=town.house(self,Vector3(-5,0,-6),2.25,Art.CREAM,tiles,preload("res://harbour_materials.gd").sample(0,"#d7b27e",3.8,true,.55))
	preload("res://lodge_architecture.gd").new().detail(cellar,false)
	obstacles(Vector2(-5,-6),Vector2(2.8125,2.475))
	art.box(self,Vector3(-6,0.18,-1.2),Vector3(5,0.36,1.7),Art.WOOD)
	for j in 4: art.jar(self,Vector3(-8+j*0.95,0.37,-1.35),0.72,"#9f6652")
	sign_at(Vector2(-9,-0.8),"葡萄酒庄")
	var vines:=preload("res://lodge_vines.gd").new()
	for x in range(10,38,4):
		for z in [-14,13]:
			var p:=Vector2(x,z)
			var v:=art.group(self,surface(p))
			vines.draw(v,art,x+z)
			obstacles(p,Vector2(1.9,0.85))
	lodge_turn_sign()
	sign_at(Vector2(142,-7),"西湾石桥")
	var temple:=art.group(self,Vector3(188,0,-7))
	art.box(temple,Vector3(0,0.36,0),Vector3(10.8,0.72,6.8),Art.SAND)
	for x in [-4,-2,0,2,4]:
		for z in [-2.5,2.5]: art.column(temple,Vector3(x,0.70,z),4)
	art.box(temple,Vector3(0,4.88,0),Vector3(11,0.45,7.0),Art.CREAM)
	art.tile_roof(temple,Vector3(0,5.63,0),11.5,7.4)
	obstacles(Vector2(188,-7),Vector2(5.55,3.4))
	for k in 3: art.box(self,Vector3(184.3,0.10+k*0.10,-3+k*-0.42),Vector3(4,0.20+k*0.2,0.9),Art.CREAM)
	art.box(self,Vector3(191,0.36,6.4),Vector3(6.6,0.72,2.3),Art.WOOD)
	obstacles(Vector2(191,6.4),Vector2(3.4,1.2))
	sign_at(Vector2(181,-6),"神庙正阶")
	sign_at(Vector2(194,4),"侧院卸货")
	for x in [170,179,197]:
		town.house(self,Vector3(x,0,13.5),1.45,Art.SAND)
		obstacles(Vector2(x,13.5),Vector2(2.5,2.2))
	for cx in [172,178]:
		var stall:=art.group(self,Vector3(cx,0,8.6))
		for sx in [-1.4,1.4]:
			for sz in [-0.78,0.78]:
				art.beam(stall,Vector3(sx,0,sz),Vector3(sx,2.15,sz),0.065,Art.WOOD)
		for j in 7:
			var cloth:=art.box(stall,Vector3(-1.5+j*0.50,2.15,0),Vector3(0.51,0.10,2.1),Art.CREAM if j%2==0 else Art.RED)
			cloth.rotation.x=-0.12
		art.box(stall,Vector3(0,0.72,0),Vector3(2.85,0.16,1.32),Art.WOOD)
		for j in 5: art.jar(stall,Vector3(-1.1+j*0.53,0.82,0),0.46,"#b06f49")
		obstacles(Vector2(cx,8.6),Vector2(1.65,0.99))
	var lodge:Node3D=town.house(self,Vector3(3,0,14.0),1.55,"#e3d6b8",tiles,lime)
	lodge.rotation.y=PI
	preload("res://lodge_verge.gd").new().build(self)
	preload("res://lodge_trackside.gd").new().build(self)
	preload("res://lodge_headland.gd").new().build(self)
	obstacles(Vector2(3,14),Vector2(2.25,1.95))
	art.moon(self,Vector3(3,5.1,14),0.8)
	var lintel:=art.group(lodge,Vector3(.30,2.28,1.19))
	art.box(lintel,Vector3.ZERO,Vector3(1.22,.31,.069),"#70533f")
	art.box(lintel,Vector3(0.,0.,.040),Vector3(1.15,.244,.031),"#3a615b")
	town.sign_text(lintel,"月桂客舍",Vector3(0,0,.065),.0055)
	sign_at(GROVE+Vector2(0,3),"静风亭")
	for off in [-2.2,2.2]:
		art.cypress(self,surface(GROVE+Vector2(off,4)),1.2)
	art.box(self,surface(GROVE+Vector2(0,3.5))+Vector3.UP*0.4,Vector3(2.5,0.18,0.6),Art.WOOD)
	# The hairpins wind between visible rock spurs, with room to crawl around either tip.
	var coastal_rock:=preload("res://coastal_craft.gd").new()
	for data in [[68.0,-6.0,11.8],[95.0,6.0,11.8],[119.0,-10.5,6.2]]:
		var cx:float=data[0]
		var cz:float=data[1]
		var span:float=data[2]
		if cx==95:
			# A stepped vineyard and a press tower mark the sheltered side of the pass.
			var ledge:=Vector2(cx,cz)
			store_wall(ledge,Vector2(4.2,2*(span+0.5)),1.35)
			store_wall(ledge+Vector2(0,2),Vector2(3.4,span*1.35),2.05)
			town.house(self,surface(Vector2(cx,cz))+Vector3.UP*2.1,1.35,Art.CREAM)
			for row in range(4):
				var vine:=ledge+Vector2(0,row*2.8-5.0)
				art.ball(self,surface(vine)+Vector3.UP*2.1,Vector3(3.3,1.2,1.7),"#517647",true)
			obstacles(Vector2(cx,cz),Vector2(1.9,span+0.5))
			continue
		for k in 5:
			var p:=Vector2(cx+(k%2)*0.35,cz-span+k*span*0.5)
			coastal_rock.outcrop(self,surface(p)+Vector3.UP*1.12,Vector3(5.0,5.2+k%2,span*.64),int(cx)+k)
		obstacles(Vector2(cx,cz),Vector2(1.9,span+0.5))
	for x in range(47,140,6):
		var edge:=Vector2(x,path_z(x)-3.4)
		art.cyl(self,surface(edge)+Vector3.UP*0.25,0.17,0.14,0.51,Art.CREAM)
	for x in [82,110]:
		var p:=Vector2(x,-5.8)
		art.beam(self,surface(p),surface(p)+Vector3.UP*3.3,0.075,Art.WOOD)
		art.box(self,surface(p)+Vector3(0.05,3.0,0.75),Vector3(0.1,0.48,1.5),Art.RED)
	sign_at(Vector2(51,8),"岬角山道")
	sign_at(Vector2(128,-6),"横风口")

	# A wine press splits the vineyard into a high and low approach.
	var press:Node3D=town.house(self,surface(Vector2(23,0)),1.95,Art.CREAM,tiles,lime)
	press.rotation.y=PI
	preload("res://lodge_architecture.gd").new().build(lodge,press)
	obstacles(Vector2(23,0),Vector2(2.6,2.30))
	for x in [19,27]:
		obstacles(Vector2(x,0),Vector2(0.45,0.45))
	# Rooftop and trees reveal the market only after rounding the last bluff.
	town.house(self,surface(Vector2(135,-8)),1.7,Art.SAND)
	obstacles(Vector2(135,-8),Vector2(2.25,1.95))
	art.cypress(self,surface(Vector2(132,-9)),1.4)

	loading_aisle(Vector2(-6,6.6))
	loading_aisle(Vector2(175,-5.2))
	enclosed_store(Vector2(-6,6.6),1)
	enclosed_store(Vector2(175,-5.2),-1)

func loading_aisle(door:Vector2)->void:
	for side in [-1,1]:
		var center:=door+Vector2(side*2.78,0)
		obstacles(center,Vector2(1.92,0.36))
		for j in 4:
			var crate:=art.crate(self,surface(center+Vector2(j*0.94-1.41,0)),0.99)
			if j%3==1: art.crate(crate,Vector3(0,0.90,0),0.83)
		var post:=door+Vector2(side*0.92,0)
		art.cyl(self,surface(post)+Vector3.UP*0.69,0.085,0.085,1.38,Art.TEAL)
		art.ball(self,surface(post)+Vector3.UP*1.40,Vector3.ONE*0.22,Art.GOLD)

func store_wall(center:Vector2,size:Vector2,height:float)->void:
	obstacles(center,size*0.5)
	var base:=surface(center)
	var wall:=art.box(self,base+Vector3.UP*(height*0.5),Vector3(size.x,height,size.y),"#eed8ac")
	if center.x<4. and center.y>6.:
		preload("res://lodge_court_wall.gd").finish(wall,base,size,height)
		return
	art.box(self,base+Vector3.UP*height,Vector3(size.x+0.10,0.13,size.y+0.10),Art.RED)
	art.box(self,base+Vector3.UP*0.22,Vector3(size.x+0.04,0.42,size.y+0.04),"#b69d75")

func enclosed_store(door:Vector2,inside:float)->void:
	for side in [-1,1]:
		store_wall(door+Vector2(side*4.74,inside*4.30),Vector2(0.46,8.75),1.57)
	store_wall(door+Vector2(0,inside*8.60),Vector2(9.88,0.50),2.35)
	# An offset rack breaks the straight line from the stock bay to the door.
	var rack:=door+Vector2(-2.1,inside*4.35)
	store_wall(rack,Vector2(4.30,0.46),1.05)
	for n in 4:
		art.jar(self,surface(rack)+Vector3(n*0.9-1.35,1.14,0),0.52,Art.WOOD)
