extends Node3D
const ORIGIN:=Vector2(-492,-352)
const NX:=489
const NZ:=353
const Art:=preload("res://workshop.gd")
const Craft:=preload("res://coastal_craft.gd")
const Trees:=preload("res://mediterranean_canopy.gd")
const Olive:=preload("res://lodge_olive.gd")
var art:=Art.new()
var craft:=Craft.new()
var grid:PackedFloat32Array
var routes:Array
var nodes:Dictionary={}
var shore:=PackedVector2Array()
var obstacle_cells:Dictionary={}
var lanes:Dictionary={}
var signed_lanes:Dictionary={}
var obstacles:Array[Vector3]=[]
var boat:Node3D
var rotor:Node3D
var bell:Node3D
var pins:Dictionary={}
var cave_path:=PackedVector2Array()

static func survey_axis(v:float)->float:
	var a:=absf(v)
	return signf(v)*(1.08*minf(a,80.)+1.62*clampf(a-80.,0.,60.)+2.45*maxf(0.,a-140.))
static func projected(p:Vector2)->Vector2:return Vector2(survey_axis(p.x),survey_axis(p.y))
func build()->void:
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://ringbay/roads.json"))
	grid=FileAccess.get_file_as_bytes("res://ringbay/elevation.bin").to_float32_array()
	for key in data.nodes:
		var v:Array=data.nodes[key];nodes[key]=Vector2(v[0],v[1])
	for v:Array in data.shore:shore.append(Vector2(v[0],v[1]))
	routes=data.routes
	for route:Dictionary in routes:
		for i in route.path.size()-1:
			var a:Array=route.path[i];var b:Array=route.path[i+1]
			var seg:=Vector4(a[0],a[2],b[0],b[2])
			var cell:=Vector2i(floori(a[0]/16.),floori(a[2]/16.))
			if not lanes.has(cell):lanes[cell]=[]
			lanes[cell].append(seg)
			if route.grade!="open":
				if not signed_lanes.has(cell):signed_lanes[cell]=[]
				signed_lanes[cell].append(seg)
	land_mesh()
	var water:=MeshInstance3D.new();var plane:=PlaneMesh.new();plane.size=Vector2(4000,4000);water.mesh=plane
	var mat:=ShaderMaterial.new();mat.shader=preload("res://tide_sea.gdshader");mat.set_shader_parameter("harbour_shelf",true);mat.set_shader_parameter("open_cove",true)
	water.material_override=mat;add_child(water);water.position.y=-.25
	build_sites();coast_detail();outer_districts();build_sea_cave();build_roadside_groups();plant();index_obstacles()
	dress_shoulders()

func build_roadside_groups()->void:
	# Slabs dip in the same direction as the broken face above the road.
	# The long axes lead the eye along the bend; leave the outside shoulder open.
	var groups:=[[Vector2(8,-69),-.62,1.],[Vector2(32,-54),-.62,.68],
		[Vector2(268,-196),.26,1.25],[Vector2(292,-178),.26,.78]]
	for entry:Array in groups:
		var axis:=Vector2.from_angle(float(entry[1]))
		for i in 4:
			var p:Vector2=entry[0]+axis*(i-1.4)*3.1+axis.orthogonal()*sin(i*2.1)*1.8
			var span:float=float(entry[2])*(6.6-i*.94)
			if distance_to_road(p)<4.6+span*.5:continue
			var block:=site(p,span*.49);block.rotation.y=-float(entry[1])
			block.position.y=minf(block.position.y,minf(height(p-axis*span*.33),height(p+axis*span*.33))) - .82
			var tilt:=art.group(block);tilt.rotation.z=.23;tilt.rotation.x=-.18
			craft.outcrop(tilt,Vector3.UP*(.43+i*.12),Vector3(span,2.4+i*.28,span*.58),718+i)
			darken_rock(tilt);craft.batch(block)
	# A dark group behind the light sails keeps them readable from the orchard.
	var trees:Array[Transform3D]=[]
	for p:Vector2 in [Vector2(-41,25),Vector2(-38,26),Vector2(-40,30),Vector2(-35,28),Vector2(-33,30)]:
		if distance_to_road(p)<5.:continue
		var h:=8.+2.*sin(p.x*.7)
		trees.append(Transform3D(Basis(Vector3.UP,p.x).scaled(Vector3(h*.31,h,h*.31)),point(p)+Vector3.UP*h*.5))
		obstacles.append(Vector3(p.x,p.y,1.4))
	Trees.stand(self,Trees.cypress_mesh(1),trees)
	# A wind-shaped oak frames the mill reveal, with lower olives behind it.
	# Their clear trunks keep the driving line open beneath the canopy.
	var crowns:Array[Transform3D]=[]
	for p:Vector2 in [Vector2(-99,40),Vector2(-106,47),Vector2(-127,5),Vector2(161,-28),Vector2(173,-34)]:
		if distance_to_road(p)<7. or not clear(p):continue
		var size_m:=5.4+1.7*cos(p.x*.46)
		crowns.append(Transform3D(Basis(Vector3.UP,p.y*.26).scaled(Vector3(size_m*1.05,size_m*.95,size_m*.83)),point(p)))
		obstacles.append(Vector3(p.x,p.y,1.52))
	Trees.stand(self,Olive.holm_oak(2),crowns)

# Sparse clumps break the junction between the tyre-worn lane and the meadow.
func dress_shoulders()->void:
	var rng:=RandomNumberGenerator.new();rng.seed=80391
	var blades:=SurfaceTool.new();blades.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 22:
		var angle:=rng.randf()*TAU
		var stem:=Vector3(cos(angle),0.,sin(angle))*rng.randf_range(.02,.65)
		var width:=Vector3(-sin(angle),0.,cos(angle))*rng.randf_range(.035,.085)
		var tip:=stem*1.38+Vector3.UP*rng.randf_range(.22,.76)
		var foot:=Color("#50603b");var head:=Color("#959660") if i%3 else Color("#ae9c64")
		for v:Vector3 in [stem-width,stem+width,tip]:
			blades.set_color(head if v==tip else foot);blades.set_normal(Vector3.UP);blades.add_vertex(v)
	var mat:=ShaderMaterial.new();mat.shader=preload("res://ringbay/verge_wind.gdshader")
	blades.set_material(mat);var tuft:=blades.commit()
	for road:Dictionary in routes:
		if road.grade=="open":continue
		var plots:Array[Transform3D]=[];var path:Array=road.path
		for i in range(1,path.size()-1,3):
			var a:Array=path[i];var b:Array=path[i+1]
			var axis:=Vector2(b[0]-a[0],b[2]-a[2]).normalized()
			var sign_value:=1. if rng.randf()>.5 else -1.
			var seed_point:=Vector2(a[0],a[2])+axis.orthogonal()*rng.randf_range(4.4,8.6)*sign_value
			if seed_point.y < -145. and seed_point.x>115.:continue
			for k in 7:
				var p:=seed_point+axis*rng.randf_range(-2.8,2.8)+axis.orthogonal()*rng.randf_range(-1.1,1.1)
				if height(p)<2. or absf(height(p+axis)-height(p))>.9 or cave_distance(p)<12. or distance_to_road(p)<3.7:continue
				var scale_factor:=rng.randf_range(.72,1.34)
				plots.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3.ONE*scale_factor),point(p)))
		Trees.stand(self,tuft,plots)

# Sections follow the existing cape road, including its bends and gradient.
# The inner arch, two rock shoulders and crown form one continuous solid shell.
func build_sea_cave()->void:
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var previous:=PackedVector3Array()
	for route:Dictionary in routes:
		if route.a!="headland" or route.b!="port":continue
		var path:Array=route.path
		for i in range(int(path.size()*.18),int(path.size()*.54),3):
			var a:Array=path[i];var b:Array=path[i+1]
			var p:=Vector2(a[0],a[2]);var side:=Vector2(b[0]-a[0],b[2]-a[2]).normalized().orthogonal()
			cave_path.append(p)
			var crest:=2.4*sin(i*.47);var tilt:=1.4*cos(i*.53)
			var outline:=[Vector2(-7,-2),Vector2(-6.8,6),Vector2(-3.9,10+tilt*.4),Vector2(2,11.5),Vector2(6.2,8.4),Vector2(7.8,-2),Vector2(21,-5),Vector2(17,12+crest),Vector2(6,21+crest),Vector2(-4,23+tilt),Vector2(-17,17+crest),Vector2(-24,-5)]
			var ring:=PackedVector3Array()
			for offset:Vector2 in outline:
				offset.x+=.78*sin(i*.65+offset.y*.43)+.54*cos(i*.39-offset.y*.36)
				var q:=p+side*offset.x
				var y:=float(a[1])+offset.y
				if offset.y<0:y=minf(y,height(q)-2.)
				ring.append(Vector3(q.x,y,q.y))
			if previous.is_empty():cave_face(surface,ring)
			else:
				for j in ring.size():
					var k:=(j+1)%ring.size()
					var color:=Color("#796453") if j<5 else Color("#aa8d6e")
					for vertex:Vector3 in [previous[j],previous[k],ring[k],previous[j],ring[k],ring[j]]:
						surface.set_color(color);surface.set_smooth_group(-1);surface.add_vertex(vertex)
			previous=ring
			for sign_value:float in [-1.,1.]:
				for offset:float in [9.,13.,17.,20.]:
					var wall:=p+side*sign_value*offset
					obstacles.append(Vector3(wall.x,wall.y,3.1))
		cave_face(surface,previous)
	surface.generate_normals()
	var mat:=ShaderMaterial.new();mat.shader=preload("res://ringbay/cave_rock.gdshader")
	mat.set_shader_parameter("rock",preload("res://art/limestone_scan.jpg"))
	surface.set_material(mat)
	var shell:=MeshInstance3D.new();shell.mesh=surface.commit();add_child(shell)

func cave_face(surface:SurfaceTool,ring:PackedVector3Array)->void:
	for i in 5:
		var j:=11-i
		for vertex:Vector3 in [ring[i],ring[i+1],ring[j-1],ring[i],ring[j-1],ring[j]]:
			surface.set_color(Color("#99816b"));surface.set_smooth_group(-1);surface.add_vertex(vertex)

func cave_distance(p:Vector2)->float:
	if cave_path.is_empty() or p.distance_squared_to(cave_path[cave_path.size()/2])>6400.:return 100.
	var best:=100.
	for i in cave_path.size()-1:
		best=minf(best,p.distance_to(Geometry2D.get_closest_point_to_segment(p,cave_path[i],cave_path[i+1])))
	return best

func height(p:Vector2)->float:
	var step:Vector2=(p-ORIGIN)*.5
	var col:=clampi(floori(step.x),0,NX-2);var row:=clampi(floori(step.y),0,NZ-2)
	var t:Vector2=(step-Vector2(col,row)).clamp(Vector2.ZERO,Vector2.ONE)
	var k:=row*NX+col
	if t.x+t.y<=1.:return grid[k]+t.x*(grid[k+1]-grid[k])+t.y*(grid[k+NX]-grid[k])
	return grid[k+NX+1]+(1.-t.x)*(grid[k+NX]-grid[k+NX+1])+(1.-t.y)*(grid[k+1]-grid[k+NX+1])

func point(p:Vector2)->Vector3:return Vector3(p.x,height(p),p.y)

func distance_to_road(p:Vector2,formal_only:=false)->float:
	var network:=signed_lanes if formal_only else lanes
	var cell:=Vector2i(floori(p.x/16.),floori(p.y/16.));var best:=400.
	for i in range(-1,2):
		for j in range(-1,2):
			for seg:Vector4 in network.get(cell+Vector2i(i,j),[]):
				var q:=Geometry2D.get_closest_point_to_segment(p,Vector2(seg.x,seg.y),Vector2(seg.z,seg.w))
				best=minf(best,p.distance_squared_to(q))
	return sqrt(best)

func clear(p:Vector2)->bool:
	if height(p)<1.1:return false
	if obstacle_cells.is_empty():
		for v in obstacles:
			if absf(p.x-v.x)<v.z and p.distance_squared_to(Vector2(v.x,v.y))<v.z*v.z:return false
	else:
		for v:Vector3 in obstacle_cells.get(Vector2i(floori(p.x/20.),floori(p.y/20.)),[]):
			if p.distance_squared_to(Vector2(v.x,v.y))<v.z*v.z:return false
	return true

func land_mesh()->void:
	var verts:=PackedVector3Array();var norms:=PackedVector3Array();var idx:=PackedInt32Array()
	for j in NZ:
		for i in NX:
			var p:=ORIGIN+Vector2(i,j)*2.
			verts.append(Vector3(p.x,grid[j*NX+i],p.y))
			norms.append(Vector3(height(p-Vector2.RIGHT)-height(p+Vector2.RIGHT),2.,height(p-Vector2.DOWN)-height(p+Vector2.DOWN)).normalized())
			if i<NX-1 and j<NZ-1:
				var k:=j*NX+i;idx.append_array(PackedInt32Array([k,k+1,k+NX,k+1,k+NX+1,k+NX]))
	var arrays:=[];arrays.resize(Mesh.ARRAY_MAX);arrays[Mesh.ARRAY_VERTEX]=verts;arrays[Mesh.ARRAY_NORMAL]=norms;arrays[Mesh.ARRAY_INDEX]=idx
	var mesh:=ArrayMesh.new();mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var ground:=MeshInstance3D.new();ground.mesh=mesh;var m:=ShaderMaterial.new();m.shader=preload("res://ringbay/island.gdshader")
	m.set_shader_parameter("survey",preload("res://ringbay/survey.png"));m.set_shader_parameter("gravel",preload("res://art/lodge_gravel.jpg"));m.set_shader_parameter("limestone",preload("res://art/limestone_scan.jpg"))
	ground.material_override=m;add_child(ground)
	m.set_shader_parameter("aggregate",preload("res://art/lodge_gravel.jpg"))
	m.set_shader_parameter("hillside_scrub",preload("res://art/hillside_scrub.jpg"))
	m.set_shader_parameter("beds",preload("res://art/limestone_beds.jpg"))
	m.set_shader_parameter("exposure_map",preload("res://ringbay/exposure.png"))

func site(p:Vector2,r:=0.)->Node3D:
	if r>0.:obstacles.append(Vector3(p.x,p.y,r+1.35))
	return art.group(self,point(p))

func house(p:Vector2,w:float,h:float,yaw:float,theme:int)->void:
	if distance_to_road(p)<w*.59+3.3 or height(p)<2.:return
	# Follow the contour to a buildable shoulder. A villa recessed into a
	# sheer face reads like a bright triangle from the opposite side of the bowl.
	var best:=INF;var bed:=0.;var foot:=0.;var chosen:=p
	for radius:float in [0.,6.,12.]:
		for k in (1 if radius==0. else 8):
			var q:=p+Vector2.from_angle(k*PI*.25)*radius
			if height(q)<2. or distance_to_road(q)<w*.59+3.3 or not clear(q):continue
			var lo:=height(q);var hi:=lo
			for corner:Vector2 in [Vector2(-.51,-.4),Vector2(.51,-.4),Vector2(-.51,.4),Vector2(.51,.4)]:
				var y:=height(q+(corner*w).rotated(-yaw));lo=minf(lo,y);hi=maxf(hi,y)
			var score:=hi-lo+radius*.09
			if hi-lo>2.6 or score>=best:continue
			best=score;chosen=q;bed=hi+.07;foot=hi-lo+.6
	if best==INF:return
	var s:=site(chosen,w*.55);s.position.y=bed
	var g:Node3D
	if chosen.x>100. and chosen.y<68.:
		g=art.group(s);g.rotation.y=yaw
		var waterfront:=preload("res://white_sail_waterfront.gd").new()
		waterfront.store(g,w,w*.7,h,"#c9b491" if theme%2==0 else "#cabba0","#975e46")
		waterfront.hoist(g,w*.22,h-.18,w*.36)
	else:
		g=craft.villa(s,Vector3.ZERO,w,h,yaw,theme)
	var rear:=art.group(g,Vector3(0,0,-w*.358));rear.rotation.y=PI
	for side:float in [-1.,1.]:
		craft.windows(rear,Vector3(side*w*.24,h*.68,.04),side<0.,"#536f63")
	art.box(rear,Vector3(0,h*.31,.14),Vector3(w*.80,.18,.43),"#958265")
	var end:=art.group(g,Vector3(-w*.51,0,0));end.rotation.y=-PI*.5
	craft.windows(end,Vector3(0,h*.60,.03),false,"#4d655a")
	var base_depth:=foot+2.4
	var podium:=art.box(g,Vector3(0,-base_depth*.5,0),Vector3(w+.46,base_depth,w*.74),"#827865")
	podium.material_override=preload("res://harbour_materials.gd").sample(0,"#837968",2.8,false,.72)
	craft.batch(s)

func build_sites()->void:
	var forge:=site(projected(Vector2(-136,-92)),8.);preload("res://foundry_lift.gd").new().build(forge)
	for x:float in [-6.,6.]:
		for z:float in [-4.,4.]:art.column(forge,Vector3(x,0,z),11.5)
	art.box(forge,Vector3.UP*11.5,Vector3(17.,1.2,11.),"#af8a63");art.tile_roof(forge,Vector3.UP*12.2,19.,13.)
	var cast:=preload("res://bell_cast.gd").new();forge.add_child(cast);cast.position=Vector3.UP*3.6;cast.scale=Vector3.ONE*5.4
	art.beam(forge,Vector3.UP*9.6,Vector3.UP*11.3,.34,"#6b543c")
	bell=preload("res://bell_cast.gd").new();forge.add_child(bell);bell.position=Vector3(4.,1.,4.5)
	for k in 2:
		var foot:=Vector3(-8.+k*17.,0.,-5.)
		art.cyl(forge,foot+Vector3.UP*8.,1.8,1.3,17.,"#99765e",10)
	pins.forge=forge.position+Vector3.UP*9.
	var farm:=site(projected(Vector2(-133,9)),5.);craft.villa(farm,Vector3.ZERO,10.,6.,.2,2);craft.batch(farm);pins.orchard=farm.position+Vector3.UP*6.
	var mill:=site(Vector2(-52,20),4.);mill.rotation.y=-1.32
	art.cyl(mill,Vector3.UP*5.,3.5,2.6,10.,"#d7c7a7",12);art.cyl(mill,Vector3.UP*11.,3.3,.1,3.5,"#886952",10)
	rotor=art.group(mill,Vector3(0,8.5,3.1));rotor.rotation.z=.6
	for k in 4:
		var blade:=art.group(rotor);blade.rotation.z=k*PI*.5
		art.box(blade,Vector3(0,3.,0),Vector3(.20,6.2,.20),"#634c39");art.box(blade,Vector3(.57,4.3,0),Vector3(1.1,4.3,.14),"#ead6ae")
	for k in 2:
		var p:=Vector2(-2.+k*36.,-109.-k*5.);var rock:=site(projected(p),9.);rock.rotation.z=(-.32 if k==0 else .27)
		craft.outcrop(rock,Vector3.UP*(14.+k*2.),Vector3(22.,40.+k*5.,17.),114+k)
		for j in 3:craft.outcrop(rock,Vector3((j-1)*7.,3.,j*1.7),Vector3(14.,13.+j*2.,13.),272+j+k)
		darken_rock(rock)
		craft.batch(rock)
	pins.pass=point(projected(Vector2(18,-111)))+Vector3.UP*23.
	var tower:=site(projected(Vector2(-16,112)),3.2)
	art.cyl(tower,Vector3.UP*6.5,3.,1.62,13.,"#e0c8a2",12);art.cyl(tower,Vector3.UP*13.1,2.4,2.4,.75,"#976347",12)
	art.cyl(tower,Vector3.UP*14.3,1.45,1.45,2.2,"#f6ce78",10);art.cyl(tower,Vector3.UP*16.,2.3,.15,1.7,"#5c8a83",10)
	pins.lamp=tower.position+Vector3.UP*16.
	var exchange:=site(projected(Vector2(149,20)),8.)
	for k in 3:
		var s:=art.group(exchange,Vector3((k-1)*8.8,0,0));preload("res://white_sail_exchange.gd").new().customs_porch(s)
	craft.villa(exchange,Vector3(0,3.9,-2.),18.,6.5,0.,1)
	for side:float in [-1.,1.]:
		var tower_base:=art.box(exchange,Vector3(side*11.,7.,-2.),Vector3(4.6,14.,5.),"#bcac91")
		var lime:=ShaderMaterial.new();lime.shader=preload("res://port_limewash.gdshader")
		lime.set_shader_parameter("plaster",Color("#c2ab86"));lime.set_shader_parameter("base_height",7.)
		lime.set_shader_parameter("lime",preload("res://art/limestone_scan.jpg"));tower_base.material_override=lime
		for upper:float in [7.8,11.6]:
			craft.windows(exchange,Vector3(side*11.,upper,.58),true,"#526b67")
		art.box(exchange,Vector3(side*11.,13.78,-2.),Vector3(5.2,.5,5.6),"#9c8266")
		art.cyl(exchange,Vector3(side*11.,15.5,-2.),3.6,.05,4.2,"#648b83",8)
	craft.batch(exchange);pins.port=exchange.position+Vector3.UP*13.
	for k in 21:
		var p:=Vector2(110.+(k%5)*8.,-6.+floori(k/5.)*9.);if p.distance_to(Vector2(149,20))<15.:continue
		house(projected(p),5.8+k%3,3.8+k%2,.12*sin(k),k%3)
	for v:Vector2 in [Vector2(-145,-71),Vector2(-122,-99),Vector2(-148,20),Vector2(-104,2),Vector2(-63,-9),Vector2(60,82),Vector2(75,77),Vector2(88,67)]:house(projected(v),8.,4.9,.2,1)
	var tide:=preload("res://tide_art.gd").new()
	boat=tide.make_ferry(self)
	for key in ["quay","lamp"]:
		var spot:Vector2=nodes[key];var dir:Vector2=(Vector2(nodes.lamp)-Vector2(nodes.quay)).normalized()
		if key=="lamp":dir=-dir
		var dock:=art.group(self,point(spot+dir*5.));dock.rotation.y=-dir.angle()
		art.box(dock,Vector3(4.,-.45,0),Vector3(12.,.7,5.7),"#957759")
		for xx:float in [1.,8.]:
			for zz:float in [-2.4,2.4]:art.cyl(dock,Vector3(xx,-2.,zz),.24,.22,4.8,"#795f48",8)
		craft.batch(dock)
	var moor:=art.group(self,Vector3(survey_axis(171),0,survey_axis(47)));var sailboat:=tide.make_ferry(moor);sailboat.scale=Vector3.ONE*1.6;moor.rotation.y=-.8
	# Lateen yards above the loading arcade mark the final downhill bend.
	for berth in 2:
		var edge:Vector2=nodes.port+Vector2(13.+berth*12.,-3.+berth*9.)
		while height(edge)>0. and edge.x<300.:edge.x+=2.
		var hull:=tide.make_ferry(self);hull.position=Vector3(edge.x+5.,.1,edge.y)
		hull.rotation.y=-.67+berth*.19
		var mast:=art.group(hull);mast.scale=Vector3.ONE*(1.25+berth*.24)
		art.beam(mast,Vector3.ZERO,Vector3(0,16,0),.22,"#765a40")
		art.beam(mast,Vector3(-5,6,0),Vector3(3,16,0),.17,"#78563c")
		var cloth:=SurfaceTool.new();cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
		for k in 10:
			var u:=float(k)/10.;var v:=float(k+1)/10.
			for uv:Vector2 in [Vector2(u,0),Vector2(v,0),Vector2(u,1),Vector2(v,0),Vector2(v,1),Vector2(u,1)]:
				var hem:=lerpf(5.8,15.7,uv.x)
				cloth.set_uv(uv);cloth.add_vertex(Vector3(-5.+8.*uv.x,lerpf(hem,4.8+uv.x,uv.y),sin(uv.x*PI)*uv.y*1.1))
		cloth.generate_normals()
		var canvas:=ShaderMaterial.new();canvas.shader=preload("res://island_sailcloth.gdshader")
		canvas.set_shader_parameter("pigment",Color("#ddcca3"));canvas.set_shader_parameter("bleached",Color("#fff2cd"))
		cloth.set_material(canvas);var sail:=MeshInstance3D.new();sail.mesh=cloth.commit();mast.add_child(sail)

func plant()->void:
	var rng:=RandomNumberGenerator.new();rng.seed=73421
	var olives:Array[Transform3D]=[];var cypresses:Array[Transform3D]=[]
	var oaks:Array[Transform3D]=[]
	for i in 920:
		var p:=Vector2(rng.randf_range(-472.,-320.),rng.randf_range(-147.,60.))
		if ((p-Vector2(-395,-37))/Vector2(78,105)).length()>1. or distance_to_road(p)<7. or not clear(p):continue
		var gap:=smoothstep(-.2,.8,sin(p.x*.058+p.y*.033));var h:=rng.randf_range(5.7,9.4)*(1.+.28*gap)
		oaks.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(h*.78,h,h*.78)),point(p)))
		obstacles.append(Vector3(p.x,p.y,1.5))
	Trees.stand(self,Olive.holm_oak(1),oaks)
	for i in 6500:
		var p:=Vector2(rng.randf_range(-465,440),rng.randf_range(-330,313));var y:=height(p)
		if p.x>survey_axis(134) and p.y>survey_axis(96):continue
		if p.x>130. and p.y < -129.:continue
		if (p.y < -155. or (p.x < -240. and p.y < -76.)) and i%5!=0:continue
		if y<3. or distance_to_road(p)<6.5 or not clear(p):continue
		if absf(height(p+Vector2.RIGHT*1.5)-y)>1.25 or absf(height(p+Vector2.DOWN*1.5)-y)>1.25:continue
		if sin(p.x*.11+p.y*.065)+cos(p.y*.12-p.x*.043)<.48:continue
		var h:=rng.randf_range(3.,6.4)
		if i%4==0:cypresses.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(h*.28,h*1.3,h*.26)),point(p)+Vector3.UP*h*.65))
		else:olives.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(h*.7,h*.65,h*.71)),point(p)))
		obstacles.append(Vector3(p.x,p.y,1.75))
	# Cultivated rows terminate at the road shoulders.
	for j in 6:
		for i in 11:
			var p:=projected(Vector2(-154.+i*5.6,-3.+j*5.1+i*.55))
			if distance_to_road(p)<6. or height(p)<5. or not clear(p):continue
			olives.append(Transform3D(Basis(Vector3.UP,i*.48).scaled(Vector3(2.8,2.5,2.7)),point(p)));obstacles.append(Vector3(p.x,p.y,1.65))
	Trees.stand(self,Olive.row_mesh(2),olives);Trees.stand(self,Trees.cypress_mesh(1),cypresses)

func coast_detail()->void:
	var wall_set:=art.group(self)
	for route:Dictionary in routes:
		if not (route.a=="forge" and route.b=="orchard" or route.a=="market" and route.b=="port" or route.a=="lamp" and route.b=="market"):continue
		var pts:Array=route.path
		var last:=Vector3.ZERO
		for i in range(9,pts.size()-8,2):
			var v:Array=pts[i];var w:Array=pts[i+1];var p:=Vector2(v[0],v[2]);var tangent:=(Vector2(w[0],w[2])-p).normalized()
			var foot:=point(p+tangent.orthogonal()*5.8)
			if i>9:
				var axis:=foot-last;var mid:=foot.lerp(last,.5);var wall:=art.box(wall_set,mid-Vector3.UP*.53,Vector3(axis.length()+.1,1.72,.66),"#ad997c")
				wall.rotation.y=-atan2(axis.z,axis.x);wall.rotation.z=atan2(axis.y,Vector2(axis.x,axis.z).length())
				var coping:=art.box(wall_set,mid+Vector3.UP*.37,Vector3(axis.length()+.14,.16,.83),"#d2c4a0");coping.rotation=wall.rotation
				obstacles.append(Vector3(mid.x,mid.z,1.20));obstacles.append(Vector3(foot.x,foot.z,1.20))
			last=foot
	craft.batch(wall_set)
	for i in shore.size():
		if i%3==1:continue
		var p:=shore[i].lerp(shore[(i+1)%shore.size()],.37)
		if p.distance_to(nodes.quay)<23. or p.distance_to(nodes.lamp)<24.:continue
		var bank:=site(p)
		for k in 3:
			var along:=(shore[(i+1)%shore.size()]-shore[i]).normalized()
			var at:=point(p+along*(k-1)*5.)-bank.position
			craft.outcrop(bank,at+Vector3.UP*(1.3+.9*sin(i+k)),Vector3(11.+3.*sin(i),6.+2.8*cos(k+i),9.),904+i*3+k)
		darken_rock(bank)
		craft.batch(bank)
	for key in ["orchard","mill","market"]:
		var center:Vector2=nodes[key]
		for i in 5:
			var angle:=TAU*i/5.+1.35;var p:=center+Vector2.from_angle(angle)*(15.+i*1.8)
			house(p,5.8+i*.64,4.1+i*.32,angle*.3,i%3)
	for i in 3:
		var quay:=art.group(self,Vector3(survey_axis(159.+i*2.),1.1,survey_axis(32.+i*5.)))
		art.box(quay,Vector3(5.,0,0),Vector3(12.,.5,2.4),"#8c7357")
		for xx:float in [1.,9.]:
			for zz:float in [-1.,1.]:art.cyl(quay,Vector3(xx,-2.,zz),.22,.21,4.8,"#76624c",8)
		craft.batch(quay)

func index_obstacles()->void:
	for v in obstacles:
		for i in range(floori((v.x-v.z)/20.),floori((v.x+v.z)/20.)+1):
			for j in range(floori((v.y-v.z)/20.),floori((v.y+v.z)/20.)+1):
				var cell:=Vector2i(i,j)
				if not obstacle_cells.has(cell):obstacle_cells[cell]=[]
				obstacle_cells[cell].append(v)

func darken_rock(group:Node3D)->void:
	for n:Node in group.get_children():
		if n is MeshInstance3D:
			var finish:=ShaderMaterial.new();finish.shader=preload("res://bell_cutstone.gdshader")
			finish.set_shader_parameter("aggregate",preload("res://art/lodge_gravel.jpg"))
			finish.set_shader_parameter("cliff_scan",preload("res://art/limestone_scan.jpg"));n.material_override=finish

func outer_districts()->void:
	# Quarry seams cross the western hillside. Keep their working faces beside the haul road.
	var quarry:Vector2=nodes.quarry
	for j in 4:
		for k in 4:
			var foot:=quarry+Vector2(-49.+k*17.+j*3.,-17.-j*10.)
			if distance_to_road(foot)<14.:continue
			var block:=site(foot,4.);block.rotation.y=-.26
			craft.outcrop(block,Vector3.UP*1.5,Vector3(18.+k,7.+j,10.),810+j*4+k);darken_rock(block);craft.batch(block)
	var derrick:=site(quarry+Vector2(7.,12.),3.)
	for side:float in [-1.,1.]:art.beam(derrick,Vector3(0,-2.,side*3.),Vector3(1.,12.,0),.41,"#624835")
	art.beam(derrick,Vector3(-4.,10.,0),Vector3(11.,14.,0),.42,"#765940")
	art.beam(derrick,Vector3(9.,13.4,0),Vector3(9.,3.,0),.075,"#48483d")
	art.crate(derrick,Vector3(9.,2.3,0),2.5);craft.batch(derrick)
	var field:Vector2=nodes.terraces
	var crop:Array[Transform3D]=[]
	for j in 8:
		for k in 12:
			var p:=field+Vector2(-58.+k*7.,-32.+j*7.6+k*.8)
			if distance_to_road(p)<6. or height(p)<4.:continue
			crop.append(Transform3D(Basis(Vector3.UP,k*.53+j).scaled(Vector3(3.6,3.1,3.9)),point(p)))
			obstacles.append(Vector3(p.x,p.y,1.8))
	Trees.stand(self,Olive.row_mesh(1),crop)
	for j in 5:house(field+Vector2(14+j*7.,10.+j*2.8),7.5,4.9,.24,j%3)
	var temple:=site(Vector2(nodes.mesa)+Vector2(8.,-16.),6.);craft.temple(temple,Vector3.ZERO);temple.scale=Vector3.ONE*1.35;craft.batch(temple)
	for j in 7:
		var spur:=Vector2(nodes.mesa)+Vector2(-28.+j*9.,-27.-4.*sin(j))
		var rock:=site(spur);craft.outcrop(rock,Vector3.UP*1.6,Vector3(14.,10.+7.*sin(j*.58),12.),1187+j);darken_rock(rock);craft.batch(rock)
	var flats:=art.group(self)
	for i in 3:
		for j in 2:
			var p:=projected(Vector2(181,129))+Vector2(i*21.,j*25.)
			var y:=2.21+j*.15
			var salt:=art.box(flats,Vector3(p.x,y,p.y),Vector3(17.5,.19,20.4),["#86bdb1","#cbaea2","#89b7b4"][posmod(i+j,3)])
			var brine:=ShaderMaterial.new();brine.shader=preload("res://ringbay/salt_pan.gdshader")
			brine.set_shader_parameter("grit",preload("res://art/lodge_gravel.jpg"))
			brine.set_shader_parameter("brine",Color(["#65a393","#ab8f90","#7bacae"][posmod(i+j,3)]))
			salt.material_override=brine
			for side:float in [-1.,1.]:
				art.box(flats,salt.position+Vector3(side*9.,.14,0),Vector3(.6,.55,21.2),"#c3b7a3")
				art.box(flats,salt.position+Vector3(0,.14,side*10.6),Vector3(18.6,.55,.66),"#c3b7a3")
			# Keep the freight truck on the dike roads outside the pans.
			for dx:float in [-5.,0.,5.]:
				for dz:float in [-6.,0.,6.]:obstacles.append(Vector3(p.x+dx,p.y+dz,4.5))
	craft.batch(flats)
	for j in 5:house(Vector2(nodes.saltern)+Vector2(-16.+j*6.,12.+j*2.),6.2,3.7,-.2,j%3)
	var lookout:=site(Vector2(nodes.headland)+Vector2(13.,-9.),3.)
	art.cyl(lookout,Vector3.UP*4.4,3.3,2.7,11.,"#bdad91",10)
	for side:float in [-1.,1.]:
		art.beam(lookout,Vector3(0,8.,side*2.),Vector3(0,16.,0),.31,"#78583c")
	art.beam(lookout,Vector3(-4.,14.,0),Vector3(5.,14.,0),.18,"#534537")
	for j in 4:art.box(lookout,Vector3(j*1.9-2.5,12.8,0),Vector3(1.6,2.4,.11),"#ab5845" if j%2==0 else "#ead49f")
	craft.batch(lookout)

