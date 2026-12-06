extends Control
## Survey sheet and coastal itinerary. The survey draws the same coordinates as the cab map.
const PAPER:=Color("#eedeb8")
const INK:=Color("#213e39")
const SOFT:=Color("#47665a")
const SEA:=Color("#54858a")
const GOLD:=Color("#a55b34")
var survey
var font:=preload("res://harbour_fonts.gd").body()
var head:=preload("res://harbour_fonts.gd").headings()
var contours:=PackedVector2Array()
var bounds:=Rect2()
var region_key:=""

var suggested:=PackedVector2Array()
var destination:=""

func road_section(land,start:float,finish:float,old:bool)->void:
	var samples:=maxi(1,ceili(absf(finish-start)/6.))
	for i in range(samples+1):
		suggested.append(land.road(lerpf(start,finish,float(i)/samples),old))

func plan_route(job)->void:
	suggested.clear();destination=""
	if not is_instance_valid(job) or not job.has_method("ear_foot"):return
	if not job.ferry_story or job.return_trip or job.stage!="drive" or job.layby.outside:return
	var land=job.land
	var x:float=job.pos.x
	if job.learned:
		destination="沿对岸海岬进白帆港" if job.old_road and x>=land.FAR_QUAY-3. else ("翻过石耳山口去白帆港" if x<land.JOIN else "白帆港吊钟架")
		if job.old_road and x<land.JOIN:
			if x<=land.WATCH+10.:
				road_section(land,x,land.WATCH,true)
				for i in 41:suggested.append(job.crossing.plan(land,i/40.))
				x=land.FAR_QUAY
			road_section(land,x,land.JOIN,true);x=land.JOIN
		road_section(land,x,job.END,false)
	else:
		destination="旧渡湾 · 老渡工的杯声"
		var lane:PackedVector2Array=land.bay_lane
		var closest:=0
		for i in lane.size():
			if job.pos.distance_squared_to(lane[i])<job.pos.distance_squared_to(lane[closest]):closest=i
		if closest>0 and closest<lane.size()-1 and land.bay_lane_gap(job.pos)<8.:
			suggested.append(job.pos);suggested.append_array(lane.slice(closest));x=lane[-1].x
		elif job.old_road and x>=land.FAR_QUAY-6.:
			road_section(land,x,land.JOIN,true)
			road_section(land,land.JOIN,land.BAY_ENTRY,false)
			suggested.append_array(lane);x=lane[-1].x
		elif not job.old_road and x>land.FORK+70.:
			road_section(land,x,land.BAY_ENTRY,false);suggested.append_array(lane);x=lane[-1].x
		elif not job.old_road:
			road_section(land,x,land.FORK,false);x=land.FORK
		road_section(land,x,land.WATCH,true)

func open(map,job=null)->void:
	plan_route(job)
	survey=map
	var points:=PackedVector2Array([map.point])
	for path in map.paths:points.append_array(path)
	if map.inlet_polygon.size()>2:points.append_array(map.inlet_polygon.slice(0,-2))
	for place:Vector2 in map.marks.values():points.append(place)
	for reef:Vector3 in map.shoals:points.append(Vector2(reef.x,reef.z))
	bounds=Rect2(points[0],Vector2.ZERO)
	for p in points:bounds=bounds.expand(p)
	region_key=map.region
	contours.clear()
	if is_instance_valid(map.terrain):
		var sheet_area:=bounds.grow(4.)
		contours=map.Relief.lines(map.terrain,sheet_area,48,18,7. if region_key=="铜钟双弯" else 1.5)
	show();queue_redraw()

func label(at:Vector2,caption:String,px:int=16,ink:Color=INK,title:bool=false)->void:
	draw_string(head if title else font,at,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,px,ink)

func project_map(p:Vector2,frame:Rect2)->Vector2:
	var zoom:=minf((frame.size.x-92.)/maxf(12.,bounds.size.x),(frame.size.y-82.)/maxf(12.,bounds.size.y))
	return frame.get_center()+(p-bounds.get_center())*zoom

func dot(p:Vector2,r:float,ink:Color)->void:
	draw_circle(p,r+2.,PAPER,true,-1,true);draw_circle(p,r,ink,true,-1,true)

func survey_detail(frame:Rect2)->void:
	draw_rect(frame,Color("#c0d3c6") if survey.sea else Color("#d5d8b6"))
	for i in range(1,8):
		var x:=frame.position.x+frame.size.x*i/8.
		draw_line(Vector2(x,frame.position.y),Vector2(x,frame.end.y),Color("#66796328"))
	for i in range(1,6):
		var y:=frame.position.y+frame.size.y*i/6.
		draw_line(Vector2(frame.position.x,y),Vector2(frame.end.x,y),Color("#66796328"))
	if not survey.inlet_polygon.is_empty():
		var shape:=PackedVector2Array()
		for p:Vector2 in survey.inlet_polygon:shape.append(project_map(p,frame))
		draw_colored_polygon(shape,Color("#86b0aa"))
	if not contours.is_empty():
		var projected:=PackedVector2Array()
		for p in contours:projected.append(project_map(p,frame).clamp(frame.position,frame.end))
		draw_multiline(projected,Color("#83957980"),1.,true)
	if survey.shore.size()>1:
		var shore:=PackedVector2Array()
		for p:Vector2 in survey.shore:shore.append(project_map(p,frame).clamp(frame.position,frame.end))
		var fill:=shore.duplicate()
		fill.append(Vector2(shore[-1].x,frame.end.y));fill.append(Vector2(shore[0].x,frame.end.y))
		draw_colored_polygon(fill,Color("#94b8ae"));draw_polyline(shore,SEA,1.,true)
	for reef:Vector3 in survey.shoals:draw_circle(project_map(Vector2(reef.x,reef.z),frame),3.,SOFT)
	for path in survey.paths:
		var line:=PackedVector2Array()
		for p:Vector2 in path:line.append(project_map(p,frame))
		if line.size()>=2:
			draw_polyline(line,SOFT,5.,true);draw_polyline(line,PAPER,2.,true)
	if suggested.size()>1:
		var trace:=PackedVector2Array()
		for p in suggested:trace.append(project_map(p,frame))
		draw_polyline(trace,GOLD,2.5,true)
		dot(trace[-1],4.,GOLD)
	var taken:Array[Rect2]=[]
	for caption:String in survey.marks:
		var loc:=project_map(survey.marks[caption],frame)
		dot(loc,3.5,SOFT)
		var extent:=font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+8.
		for dy in [-25.,9.,-45.,28.,47.,-64.]:
			var pos:=Vector2(clampf(loc.x-extent*.5,frame.position.x+3,frame.end.x-extent-3),clampf(loc.y+dy,frame.position.y+4,frame.end.y-23.))
			var rect:=Rect2(pos,Vector2(extent,19))
			if taken.any(func(other:Rect2):return other.intersects(rect.grow(2))):continue
			draw_line(loc,rect.get_center(),SOFT,1.);draw_rect(rect,Color("#f3e9cd"));label(pos+Vector2(4,15),caption,15);taken.append(rect);break
	var here:=project_map(survey.point,frame)
	var arrow:=PackedVector2Array()
	for v in [Vector2(10,0),Vector2(-7,-6),Vector2(-4,0),Vector2(-7,6)]:arrow.append(here+v.rotated(survey.angle))
	draw_circle(here,11.,PAPER);draw_colored_polygon(arrow,GOLD)
	draw_rect(frame,SOFT,false,1.5)
	label(frame.position+Vector2(10,22),"北 ↑",15)

func _draw()->void:
	if not survey:return
	var box:=Rect2(Vector2.ZERO,size)
	draw_rect(box,PAPER);draw_rect(box.grow(-6),SOFT,false,1.)
	label(Vector2(30,49),"西湾沿岸行路图",33,INK,true)
	label(Vector2(31,78),"所在区段　"+region_key,18,SOFT)
	var frame:=Rect2(Vector2(29,99),Vector2(size.x*.58-31,size.y-160))
	survey_detail(frame)
	var col:=frame.end.x+30.
	label(Vector2(col,114),"沿途换路",22,INK,true)
	var graph:=Rect2(Vector2(col+2,139),Vector2(size.x-col-35,143))
	var stations:={"铜钟双弯":Vector2(.09,.26),"西风磨坊":Vector2(.54,.04),"西湾沿岸":Vector2(.55,.52),"潮汐船坞":Vector2(.87,.76),"冥河夜渡":Vector2(.18,.87)}
	for link in [["铜钟双弯","西风磨坊"],["铜钟双弯","西湾沿岸"],["西湾沿岸","潮汐船坞"],["西湾沿岸","冥河夜渡"],["铜钟双弯","冥河夜渡"]]:
		var start:Vector2=graph.position+stations[link[0]]*graph.size
		var end:Vector2=graph.position+stations[link[1]]*graph.size
		var ferry:bool=link[1] in ["冥河夜渡","潮汐船坞"]
		if ferry:draw_dashed_line(start,end,SEA,2.,4.,true)
		else:draw_line(start,end,SOFT,3.,true)
	for place:String in stations:
		var loc:Vector2=graph.position+stations[place]*graph.size
		var current:=region_key==place
		dot(loc,6. if current else 4.,GOLD if current else SOFT)
		var width:=font.get_string_size(place,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x+8.
		var plate:=Rect2(loc+Vector2(-width*.5,9),Vector2(width,19))
		draw_rect(plate,INK if current else PAPER)
		label(plate.position+Vector2(4,15),place,15,PAPER if current else INK)
	var advice:Dictionary={
		"铜钟双弯":["磨坊岔口","顺红棚下旧渡湾，过石耳山口进港。","送完钟，空车可从港西口去渠首。"],
		"西风磨坊":["磨坊停车场","试风架在院子里。想继续赶路，回到车边。","开下石巷，就能接回原来的山路。"],
		"西湾沿岸":["白帆港西口","向西过桥，沿水渠坡道进水轮院。","去北岬找日班蓝棚，去窑口走夜渡木阶。"],
		"潮汐船坞":["日班蓝棚","从吊运盘到系缆柱，装妥镜片再起航。","船闸通往北岬，靠岸后换车上坡。"],
		"冥河夜渡":["夜渡木阶","循航灯去双灯窑；吹响海螺，听清暗礁。","回到蓝棚木阶，可以换班上岸。"]}
	var note:Array=advice.get(region_key,[])
	if not note.is_empty():
		draw_line(Vector2(col,311),Vector2(size.x-32,311),SOFT,1.)
		label(Vector2(col,344),note[0] if destination.is_empty() else destination,20,INK,true)
		label(Vector2(col,375),note[1],15,SOFT)
		label(Vector2(col,401),note[2],15,SOFT)
	label(Vector2(30,size.y-26),"▲ 所在位置　　 ● 地标　　 双线 道路"+("　　 赭线 当前主线" if not destination.is_empty() else ""),15,SOFT)
	label(Vector2(size.x-146,size.y-26),"G / Esc　收图",17)

