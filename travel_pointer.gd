extends Control

var caption:Label
var angle:=0.
var edge:=false

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	caption=Label.new()
	add_child(caption)
	caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
	caption.add_theme_font_override("font",preload("res://harbour_fonts.gd").body())
	caption.add_theme_font_size_override("font_size",19)
	caption.add_theme_color_override("font_color",Color("#fff0cf"))
	caption.add_theme_constant_override("outline_size",6)
	caption.add_theme_color_override("font_outline_color",Color("#183234"))
	hide()

func locate(cam:Camera3D,point:Vector3,title:String,meters:float)->void:
	var area:=get_viewport_rect().size
	var center:=area*.5
	var local:=cam.to_local(point)
	var screen:=cam.unproject_position(point) if absf(local.z)>.01 else center
	var inset:=Rect2(Vector2(42,62),area-Vector2(84,150))
	edge=local.z>=-.01 or not inset.has_point(screen)
	var direction:=screen-center
	if local.z>=-.01:
		direction=Vector2(local.x,maxf(1.,local.z))
	if direction.length_squared()<.01:direction=Vector2.DOWN
	if edge:
		direction=direction.normalized()
		screen=center+direction*minf((center.x-46.)/maxf(.001,absf(direction.x)),(center.y-90.)/maxf(.001,absf(direction.y)))
	position=screen
	angle=direction.angle()
	var words:="%s　%d 米"%[title,roundi(meters)]
	if words!=caption.text:
		caption.text=words
		caption.reset_size()
	caption.position=Vector2(clampf(-caption.size.x*.5,12.-screen.x,area.x-screen.x-caption.size.x-12.),17.)
	queue_redraw()
	show()

func _draw()->void:
	var plaque:=Rect2(caption.position-Vector2(8,-1),caption.size+Vector2(16,-1))
	draw_rect(plaque,Color("#25483ff0"))
	draw_rect(Rect2(plaque.position,Vector2(2,plaque.size.y)),Color("#c8a96c"))
	draw_circle(Vector2.ZERO,15.,Color("#203737f2"),true,-1,true)
	draw_arc(Vector2.ZERO,14.,0.,TAU,28,Color("#c8af7d"),1.2,true)
	var shape:=PackedVector2Array()
	if edge:
		for v:Vector2 in [Vector2(10,0),Vector2(-6,-7),Vector2(-3,0),Vector2(-6,7)]:shape.append(v.rotated(angle))
	else:
		shape=PackedVector2Array([Vector2(0,-9),Vector2(7,0),Vector2(0,9),Vector2(-7,0)])
	draw_colored_polygon(shape,Color("#efd18d"))
