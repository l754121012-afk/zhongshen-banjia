extends PanelContainer

const INK := Color("#35594e")
const RULE := Color("#b69b6e")
const SEAL := Color("#a4563e")

func _ready()->void:
	var paper:=StyleBoxFlat.new()
	paper.bg_color=Color("#f2e7ca")
	paper.shadow_size=9
	paper.shadow_offset=Vector2(2,4)
	paper.shadow_color=Color("#15262285")
	paper.content_margin_left=29
	paper.content_margin_right=29
	paper.content_margin_top=20
	paper.content_margin_bottom=17
	add_theme_stylebox_override("panel",paper)
	draw.connect(draw_binding)

func draw_binding()->void:
	draw_rect(Rect2(0,0,8,size.y),INK)
	draw_line(Vector2(14,0),Vector2(14,size.y),RULE,1.)
	draw_line(Vector2(19,6),Vector2(size.x-6,6),RULE,1.)
	draw_line(Vector2(19,size.y-6),size-Vector2(6,6),RULE,1.)
	# Embossed road rising between two ridges, the dispatch office's route mark.
	var center:=Vector2(size.x-56,41)
	draw_arc(center,22,0,TAU,52,SEAL,1.6,true)
	draw_arc(center,18.5,-2.60,2.21,40,SEAL,.8,true)
	var ridge:=PackedVector2Array([center+Vector2(-16,5),center+Vector2(-9,-3),center+Vector2(-6,0),center+Vector2(1,-8),center+Vector2(5,-3),center+Vector2(9,-6),center+Vector2(15,1)])
	draw_polyline(ridge,SEAL,1.4,true)
	draw_polyline(PackedVector2Array([center+Vector2(2,-2),center+Vector2(-2,3),center+Vector2(3,6),center+Vector2(-4,12)]),SEAL,1.4,true)
