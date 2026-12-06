extends Control
var game
const IDS:=["forge","orchard","lamp","pass","port"]
const TITLES:=["铸钟山","果园双弯","对岸灯房","石耳山口","白帆港"]
var font:=ThemeDB.fallback_font
func map_point(p:Vector2,rect:Rect2)->Vector2:return rect.position+(p+Vector2(492,352))/Vector2(976,704)*rect.size
func _draw()->void:
	if not game or not game.ready_map:return
	if game.overview:
		for i in IDS.size():
			var p:Vector2=game.cam.unproject_position(game.land.pins[IDS[i]])
			var q:=p+Vector2(12,-18)
			draw_line(p,q,Color("#ffdb90"),1.8,true);draw_circle(q,14.,Color("#32443e"));draw_arc(q,14.,0,TAU,32,Color("#f9d995"),2,true)
			draw_string(font,q+Vector2(-9,7),str(i+1),HORIZONTAL_ALIGNMENT_CENTER,18,19,Color.IVORY)
		var names:Dictionary={"quarry":"铜岩采场","mesa":"高原风庙","terraces":"西坡梯田","saltern":"南湾盐田","headland":"东岬旗站"}
		for key:String in names:
			var q:Vector2=game.cam.unproject_position(game.land.point(game.land.nodes[key]))+Vector2(-55,-11)
			draw_string_outline(font,q,names[key],HORIZONTAL_ALIGNMENT_CENTER,110,15,4,Color("#293f3c"))
			draw_string(font,q,names[key],HORIZONTAL_ALIGNMENT_CENTER,110,15,Color("#f6e8cb"))
		draw_string_outline(font,Vector2(26,37),"环湾行路图",HORIZONTAL_ALIGNMENT_LEFT,-1,24,4,Color("#283f3e"))
		draw_string(font,Vector2(26,37),"环湾行路图",HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color.IVORY)
		var legend:="① 铸钟山    ② 果园双弯    ③ 对岸灯房    ④ 石耳山口    ⑤ 白帆港"
		draw_string_outline(font,Vector2(26,size.y-26),legend,HORIZONTAL_ALIGNMENT_LEFT,-1,18,4,Color("#283f3e"))
		draw_string(font,Vector2(26,size.y-26),legend,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color.IVORY)
		return
	var r:=Rect2(size.x-183,18,164,127);draw_rect(r.grow(3),Color("#a9a692"));draw_rect(r,Color("#28545a"))
	var poly:=PackedVector2Array()
	for p:Vector2 in game.land.shore:poly.append(map_point(p,r))
	draw_colored_polygon(poly,Color("#76805d"))
	for route:Dictionary in game.land.routes:
		if route.grade=="open":continue
		var line:=PackedVector2Array()
		for v:Array in route.path:line.append(map_point(Vector2(v[0],v[2]),r))
		draw_polyline(line,Color("#ffe0a2") if route.grade=="main" else Color("#bfc4a1"),2.8 if route.grade=="main" else 1.15,true)
	draw_dashed_line(map_point(game.land.nodes.quay,r),map_point(game.land.nodes.lamp,r),Color("#b2e8df"),1.4,3.,true)
	var destination:String="port" if game.loaded else ""
	if game.consignment!="":destination=game.LOCAL[game.consignment][0]
	if destination!="":
		var stop:=map_point(game.land.nodes[destination],r)
		draw_circle(stop,4.8,Color("#413f30"))
		draw_arc(stop,3.2,0,TAU,18,Color("#ffcd82"),1.8,true)
	var marker:=map_point(game.pos,r)
	var forward:=Vector2.from_angle(game.yaw);var side:=forward.orthogonal()
	draw_circle(marker,6.3,Color("#273d3b"))
	draw_colored_polygon(PackedVector2Array([marker+forward*8.,marker-forward*4.+side*4.,marker-forward*2.,marker-forward*4.-side*4.]),Color("#fff1cf"))
	var info:String=game.prompt()
	var width:=font.get_string_size(info,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+28
	draw_rect(Rect2(18,20,width,36),Color("#243635dc"));draw_rect(Rect2(18,20,3,36),Color("#d9a86e"))
	draw_string(font,Vector2(32,45),info,HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#f4ecd8"))
