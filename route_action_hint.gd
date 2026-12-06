extends Control
## A single available action occupies the same corner on foot and on the road.
const Fonts = preload("res://harbour_fonts.gd")
var source:Label
var last_text:=""
var key:=""
var verb:=""
var width:=0.

static func bind(label:Label)->void:
	var card=new()
	card.source=label
	label.add_child(card)

static func single_key(words:String)->String:
	var clean:=words.replace("　"," ").strip_edges()
	var space:=clean.find(" ")
	if space<=0:return ""
	var start:=clean.left(space)
	if start not in ["E","Q","空格"]:return ""
	var rest:=clean.substr(space+1).strip_edges()
	# Compound control instructions stay together on their original surface.
	if rest.is_empty() or rest.contains(" "):return ""
	return start

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	process_priority=99

func _process(_dt:float)->void:
	if not source.is_visible_in_tree():return
	if last_text!=source.text:
		last_text=source.text
		key=single_key(last_text)
		source.self_modulate.a=1. if key.is_empty() else 0.
		verb=last_text.strip_edges().substr(key.length()).strip_edges().replace("　"," ").strip_edges()
		width=ceilf(Fonts.body().get_string_size(verb,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x)
		queue_redraw()
	if not key.is_empty():global_position=Vector2(28,get_viewport_rect().size.y-66)

func _draw()->void:
	if key.is_empty():return
	var cap:=48. if key=="空格" else 30.
	var w:=cap+width+31.
	draw_rect(Rect2(2,3,w,40),Color("#14292466"))
	draw_rect(Rect2(0,0,w,40),Color("#25483ff4"))
	draw_rect(Rect2(0,0,3,40),Color("#c9ac70"))
	draw_rect(Rect2(9,6,cap,28),Color("#bc9e68"))
	draw_rect(Rect2(9,5,cap,26),Color("#f4e6c6"))
	draw_string(Fonts.body(),Vector2(9,25),key,HORIZONTAL_ALIGNMENT_CENTER,cap,17,Color("#293f37"))
	draw_string(Fonts.body(),Vector2(cap+18,27),verb,HORIZONTAL_ALIGNMENT_LEFT,-1,19,Color("#fff1d5"))
