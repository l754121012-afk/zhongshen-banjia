extends RefCounted
## Old jobs keep writing the same labels. A changed leg briefly re-opens the
## route caption, while cargo and nearby interactions retain their own timing.
var subject:=""
var since:=-1000.

func reading(next:String,now:float)->bool:
	if subject!=next or now<since:
		subject=next
		since=now
	return now-since<6.5

static func dress(label:Label,kind:String)->void:
	var box:=StyleBoxFlat.new()
	var pale:=kind=="action"
	box.bg_color=Color("#f3e5c5f5") if pale else Color("#223f39ea")
	box.border_color=Color("#b18752" if pale else "#aa995e")
	box.border_width_left=3 if kind=="title" else 1
	box.border_width_bottom=2 if pale else 1
	box.content_margin_left=13
	box.content_margin_right=14
	box.content_margin_top=5
	box.content_margin_bottom=6
	label.add_theme_stylebox_override("normal",box)
	label.add_theme_color_override("font_color",Color("#2c433b") if pale else Color("#f0e6ce"))
	label.add_theme_font_override("font",preload("res://harbour_fonts.gd").headings() if kind=="title" else preload("res://harbour_fonts.gd").body())
