extends Control
const Fonts=preload("res://harbour_fonts.gd")
const INK:=Color("#2f493f")
const MUTED:=Color("#665f4f")
const RULE:=Color("#b8a17b")
var heading:=""
var route:=""
var result:=""
var entries:Array=[]
var total:=0
var note:=""
var prompt:=""

static func present(holder:Label,caption:String,places:String,outcome:String,rows:Array,pay:int,extra:String,keys:String)->void:
	var sheet=holder.get_node_or_null("Receipt")
	if not sheet:
		sheet=new();sheet.name="Receipt";holder.add_child(sheet)
	sheet.heading=caption;sheet.route=places;sheet.result=outcome;sheet.entries=rows;sheet.total=pay;sheet.note=extra;sheet.prompt=keys
	holder.self_modulate.a=0.
	sheet.mouse_filter=Control.MOUSE_FILTER_IGNORE
	sheet.global_position=Vector2(holder.get_viewport_rect().size.x-421.,92.)
	sheet.queue_redraw()

func write_line(at:Vector2,text:String,px:int,ink:Color,serif:=false)->void:
	draw_string(Fonts.headings() if serif else Fonts.body(),at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,px,ink)
func _draw()->void:
	var dimensions:=Vector2(384.,421.+entries.size()*6.)
	draw_rect(Rect2(Vector2(3,5),dimensions),Color("#12262272"))
	draw_rect(Rect2(Vector2.ZERO,dimensions),Color("#f1e6c8"))
	draw_rect(Rect2(0,0,dimensions.x,7),Color("#57776c"))
	write_line(Vector2(23,40),"西湾港务所",19,INK,true)
	write_line(Vector2(263,40),"运输签收联",16,MUTED)
	draw_line(Vector2(22,53),Vector2(360,53),RULE)
	write_line(Vector2(22,94),heading,32,INK,true)
	write_line(Vector2(24,122),route,17,MUTED)
	draw_rect(Rect2(23,139,337,37),Color("#496d5d"))
	write_line(Vector2(35,165),result,19,Color("#fff2d2"),true)
	var y:=207.
	for row in entries:
		write_line(Vector2(25,y),str(row[0]),17,MUTED)
		draw_string(Fonts.body(),Vector2(206,y),str(row[1]),HORIZONTAL_ALIGNMENT_RIGHT,151,18,INK)
		y+=27.
	draw_line(Vector2(23,y-6),Vector2(360,y-6),RULE)
	write_line(Vector2(24,y+28),"本单运费",21,INK,true)
	draw_string(Fonts.headings(),Vector2(150,y+28),str(total)+" 枚",HORIZONTAL_ALIGNMENT_RIGHT,206,28,INK)
	if not note.is_empty():
		draw_multiline_string(Fonts.body(),Vector2(24,y+53),note,HORIZONTAL_ALIGNMENT_LEFT,335,15,2,MUTED)
	draw_line(Vector2(23,dimensions.y-52),Vector2(360,dimensions.y-52),RULE)
	write_line(Vector2(24,dimensions.y-22),prompt,17,INK)
