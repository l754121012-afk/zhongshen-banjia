extends Control
## Local survey coordinates use the same X/Z plane as terrain, berths and truck physics.
const INK:=Color("#233d37")
const PAPER:=Color("#e7dab8")
const WATER:=Color("#467b80")
const ROAD:=Color("#e5cb93")
const LAND:=Color("#657c61")
var scene_id:=0
var well_on_chart:=false
var region:=""
const Relief:=preload("res://coast_relief.gd")
var terrain
var inlet_polygon:=PackedVector2Array()
var shore:=PackedVector2Array()
var isolines:=PackedVector2Array()
var survey_center:=Vector2.INF
var relief_scale:=0.
var paths:Array[PackedVector2Array]=[]
var marks:Dictionary={}
var shoals:Array[Vector3]=[]
var point:=Vector2.ZERO
var angle:=0.
var scale_m:=1.
var refresh:=0.
var sea:=false
var font:=preload("res://harbour_fonts.gd").body()
const PANEL:=Vector2(188,112)

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	clip_contents=true
	size=PANEL
	hide()

func xz(p:Vector3)->Vector2:return Vector2(p.x,p.z)

func read_area(job,world)->void:
	paths.clear();marks.clear();shoals.clear();inlet_polygon.clear();shore.clear();isolines.clear();sea=false;terrain=null;survey_center=Vector2.INF
	if job.has_method("ear_foot"):
		region="铜钟双弯";terrain=job.land
		var main:=PackedVector2Array()
		var back:=PackedVector2Array()
		for x in range(0,int(job.END)+1,4):main.append(job.land.road(x))
		for x in range(int(job.land.FORK),int(job.land.JOIN)+1,4):back.append(job.land.road(x,true))
		paths.assign([main,job.mill_spur,job.canal_spur])
		if job.land.ferry_basin:
			var segment:=PackedVector2Array()
			for point in back:
				if job.land.inlet.depth(job.land,point)<0.:segment.append(point)
				elif not segment.is_empty():
					paths.append(segment);segment=PackedVector2Array()
			if not segment.is_empty():paths.append(segment)
		else:paths.append(back)
		if not job.land.bay_lane.is_empty():
			paths.append(job.land.bay_lane);inlet_polygon=job.land.inlet.outline(job.land)
		marks={"铸钟山":job.land.road(0.),"帆匠营地":job.land.road(job.land.CAMP,true),"旧渡湾":job.land.road(job.land.WATCH,true,8.6),"石耳山口":job.land.road(job.coast.HORN),"果园":job.land.road(248.,false,6.),"磨坊岔口":job.land.road(431.,false,-9.),"渠首沿岸路":job.land.road(job.CANAL_EXIT_X,false,3.2),"码头":job.land.road(job.END)}
	elif job==world:
		region="西湾沿岸";terrain=job.land
		for x in range(-20,211,2):shore.append(Vector2(x,job.land.coast_edge(x)))
		var main:=PackedVector2Array()
		for x in range(-9,196,2):main.append(Vector2(x,job.land.path_z(x)))
		paths.append(main)
		paths.append(PackedVector2Array([Vector2(102,job.land.path_z(102)),Vector2(110,19),job.spring.HEAD,Vector2(122,19),Vector2(136,job.land.path_z(136))]))
		marks=job.coast.STOPS.duplicate();marks["月桂园"]=job.spring.GARDEN;marks["酒庄"]=job.Map.CELLAR;marks["神庙"]=job.Map.STEPS
		well_on_chart=job.spring.discovered
		if well_on_chart:marks["石耳泉亭"]=job.spring.cove.WELL
	elif job.has_method("wind_units"):
		region="西风磨坊";terrain=job.land
		paths.append(PackedVector2Array(job.Terrain.APPROACH))
		paths.append(PackedVector2Array([Vector2(3,0),Vector2(16,1),Vector2(30,0),Vector2(47,0),Vector2(job.Terrain.BRIDGE_START,0)]))
		paths.append(PackedVector2Array([Vector2(job.Terrain.BRIDGE_END,0),Vector2(85,0),job.Terrain.MILL_PORT]))
		if job.get("roadside")==true:paths.append(PackedVector2Array([job.LANE_MOUTH,job.LANE_PARK]))
		paths.append(PackedVector2Array(job.Terrain.STONE_ROAD));paths.append(PackedVector2Array(job.Terrain.HOLLOW))
		marks={"停靠场":job.Terrain.MILL_PORT}
		if job.get("roadside")==true and job.stage=="visit":
			marks={"回双弯":job.ROAD_GATE,"试风架":job.TEST_STAND}
	elif job.has_method("next_harbour"):
		region="冥河夜渡";sea=true
		for i in job.PORTS.size():marks[job.NAMES[i]]=job.PORTS[i]
		if job.has_method("depart_blue_quay"):marks["蓝棚"]=job.BERTH
	elif job.has_method("cell_world"):
		region="潮汐船坞"
		if job.stage=="depot":
			marks={"吊运盘":xz(job.cell_world(job.DOCK)),"系缆柱":xz(job.cell_world(job.HELM))}
			for cell:Vector2i in job.BLOCKED:shoals.append(Vector3(cell.x*job.CELL_SPACING,.85,cell.y*job.CELL_SPACING))
		elif job.stage=="hill":
			for branch in [job.hill.ENTRY,[job.hill.FORK,job.hill.JOIN],job.hill.BYPASS,job.hill.LAST]:
				var trace:=PackedVector2Array()
				for node:Vector3 in branch:trace.append(xz(node))
				paths.append(trace)
			marks={"上岸":xz(job.hill.START),"驿站":xz(job.hill.POST),"北岬":xz(job.hill.FINISH)}
		else:
			sea=job.stage in ["sea","upper"]
			marks={"船闸":job.LOCK,"泊位":job.BERTH}
	else:region=""

var mode:=""
func follow(job,world,dt:float)->void:
	var next_mode:=str(job.stage)
	if scene_id!=job.get_instance_id() or mode!=next_mode or (job==world and well_on_chart!=world.spring.discovered):
		scene_id=job.get_instance_id();mode=next_mode;read_area(job,world);refresh=0.
	if region.is_empty():hide();return
	position=Vector2(get_viewport_rect().size.x-PANEL.x-22,20)
	show();refresh-=dt
	if refresh>0.:return
	refresh=.09
	if job.has_method("next_harbour"):
		shoals.clear()
		for i in mini(job.reefs.size(),job.reveal.size()):
			if job.reveal[i]>0.:shoals.append(job.reefs[i])
	scale_m=1.55
	if job.has_method("ear_foot"):
		point=job.porter if job.layby.outside or mode in ["yard","altar"] else job.pos
		angle=PI*.5-job.worker.rotation.y if job.layby.outside or mode in ["yard","altar"] else job.yaw
		scale_m=3.2 if job.layby.outside else .76
	elif job.has_method("cell_world"):
		point=xz(job.courier.global_position if mode=="depot" else (job.hill.van.global_position if mode=="hill" else job.ferry.global_position))
		angle=job.hill.heading if mode=="hill" else (PI*.5-job.courier.rotation.y if mode=="depot" else job.yaw)
		scale_m=4. if mode=="depot" else 1.4
	else:
		point=job.visit_pos if mode=="visit" and "visit_pos" in job else job.pos
		angle=float(job.heading) if job.has_method("next_harbour") else -float(job.heading)
		if mode=="visit":scale_m=4.3;angle=PI*.5-job.visitor.rotation.y
		if mode in ["porter_load","porter_drop","load"] and is_instance_valid(job.get("porter")):
			var walker=job.porter.get("courier")
			if is_instance_valid(walker):point=xz(walker.global_position);angle=PI*.5-walker.rotation.y;scale_m=4.3
	if is_instance_valid(terrain) and (point.distance_squared_to(survey_center)>pow(23./scale_m,2) or relief_scale!=scale_m):
		survey_center=point;relief_scale=scale_m
		var span:=Vector2(246,176)/scale_m
		isolines=Relief.lines(terrain,Rect2(point-span*.5,span),16,12,4. if region=="铜钟双弯" else 1.4)
	queue_redraw()

func project(p:Vector2)->Vector2:return Vector2(94,67)+(p-point)*scale_m
func _draw()->void:
	draw_rect(Rect2(Vector2.ZERO,PANEL),INK)
	var frame:=Rect2(3,3,182,106)
	draw_rect(frame,WATER if sea else LAND)
	if not inlet_polygon.is_empty():
		var basin:=PackedVector2Array()
		for p in inlet_polygon:basin.append(project(p))
		draw_colored_polygon(basin,WATER)
	if not shore.is_empty():
		var coast:=PackedVector2Array()
		for p in shore:coast.append(project(p))
		var fill:=coast.duplicate()
		fill.append(project(Vector2(shore[-1].x,600)));fill.append(project(Vector2(shore[0].x,600)))
		draw_colored_polygon(fill,WATER);draw_polyline(coast,Color("#adbca0"),1.5,true)
	if not isolines.is_empty():
		var projected:=PackedVector2Array()
		for p in isolines:projected.append(project(p))
		draw_multiline(projected,Color("#b6c39a58"),1.,true)
	for reef in shoals:
		draw_circle(project(Vector2(reef.x,reef.z)),maxf(1.6,reef.y*scale_m),Color("#9caa85"))
	for path in paths:
		var line:=PackedVector2Array()
		for p in path:line.append(project(p))
		if line.size()>1:
			draw_polyline(line,INK,5.,true);draw_polyline(line,ROAD,2.5,true)
	var occupied:Array[Rect2]=[]
	for title:String in marks:
		var at:=project(marks[title])
		if not Rect2(7,28,174,76).has_point(at):continue
		draw_circle(at,3.5,Color("#f1d293"))
		var width:=font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
		var rect:=Rect2(Vector2(clampf(at.x+4.,5.,181.-width),clampf(at.y-18.,26.,89.)),Vector2(width+3,16))
		if occupied.any(func(other:Rect2):return other.intersects(rect)):continue
		occupied.append(rect);draw_rect(rect,Color("#28453bea"));draw_string(font,rect.position+Vector2(1,13),title,HORIZONTAL_ALIGNMENT_LEFT,-1,13,PAPER)
	var metres:=20. if scale_m<1. else (5. if scale_m>3. else 10.)
	var span:=metres*scale_m
	draw_rect(Rect2(6,92,48,15),Color("#294537c9"))
	draw_line(Vector2(10,104),Vector2(10+span,104),PAPER,1.)
	draw_string(font,Vector2(10,102),str(int(metres))+" m",HORIZONTAL_ALIGNMENT_LEFT,-1,10,PAPER)
	var tip:=project(point)
	var poly:=PackedVector2Array()
	for v in [Vector2(8,0),Vector2(-6,-5),Vector2(-3,0),Vector2(-6,5)]:poly.append(tip+v.rotated(angle))
	draw_circle(tip,8.4,INK);draw_colored_polygon(poly,Color("#ffbc70"))
	draw_rect(Rect2(0,0,PANEL.x,23),INK)
	draw_string(font,Vector2(9,17),region,HORIZONTAL_ALIGNMENT_LEFT,-1,15,PAPER)
	draw_string(font,Vector2(106,16),"G 全图",HORIZONTAL_ALIGNMENT_LEFT,-1,12,PAPER)
	draw_string(font,Vector2(155,16),"N ↑",HORIZONTAL_ALIGNMENT_LEFT,-1,12,PAPER)
	draw_rect(Rect2(Vector2.ONE,PANEL-Vector2.ONE*2),Color("#bfaa79"),false,1.)
