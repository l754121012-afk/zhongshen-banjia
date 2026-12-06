extends Control

signal selected(index:int)
signal closed
const Fonts=preload("res://harbour_fonts.gd")
const NAMES=["酒庄的车","北岬的镜片","卡戎的夜班","磨坊的一袋风","蓝窗的炉火","木阶上的灯","泉神的水道","第一声港钟"]
const KEYS=["E","N","M","V","H","L","G","B"]
var continuation:=Button.new()
var rows:Array[Button]=[]
var entry_box:=GridContainer.new()
var latest:=Label.new()
var heading:=Label.new()
var history_title:=Label.new()
var detail:=Label.new()
var cover:=TextureRect.new()
var allowed:int=0
var current:=7
var close:=Button.new()

func style(b:Button,primary:=false)->void:
	b.add_theme_font_override("font",Fonts.body())
	b.add_theme_font_size_override("font_size",22 if primary else 18)
	b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	b.alignment=HORIZONTAL_ALIGNMENT_LEFT
	for state in ["normal","hover","focus","pressed"]:
		var paper:=StyleBoxFlat.new()
		paper.bg_color=Color("#33594f" if state=="normal" else "#477163") if primary else Color("#e7d8b6" if state=="normal" else "#d8c597")
		paper.border_color=Color("#a56143" if primary else "#b69d70")
		paper.border_width_left=5 if primary else 2
		paper.border_width_bottom=1
		paper.content_margin_left=16
		paper.content_margin_right=12
		if state=="focus":
			paper.draw_center=false
			paper.set_border_width_all(2)
			paper.border_color=Color("#a36546")
		b.add_theme_stylebox_override(state,paper)
	for key in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]:
		b.add_theme_color_override(key,Color("#ffefd4") if primary else Color("#34483e"))

func _draw()->void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("#243e39f2"))
	draw_rect(Rect2(39,23,1204,671),Color("#10252290"))
	draw_rect(Rect2(33,17,1204,671),Color("#eee1c1"))
	draw_rect(Rect2(33,17,15,671),Color("#517067"))
	draw_rect(Rect2(49,17,4,671),Color("#b89863"))
	draw_line(Vector2(63,30),Vector2(1222,30),Color("#c3aa7b"))
	draw_line(Vector2(63,674),Vector2(1222,674),Color("#c3aa7b"))
	draw_line(Vector2(452,147),Vector2(452,637),Color("#c9b68c"))
	draw_line(Vector2(475,351),Vector2(1165,351),Color("#b59c71"))
	draw_rect(Rect2(81,166,350,410),Color("#564e3d60"))
	draw_rect(Rect2(74,157,355,414),Color("#fff4dc"))
	draw_rect(Rect2(79,162,345,403),Color("#ab9373"),false,1.)
func label_at(l:Label,p:Vector2,words:String,sz:int,ink:String,serif:=false)->void:
	add_child(l);l.position=p;l.text=words;l.add_theme_font_override("font",Fonts.headings() if serif else Fonts.body())
	l.add_theme_font_size_override("font_size",sz);l.add_theme_color_override("font_color",Color(ink))

func _ready()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);mouse_filter=Control.MOUSE_FILTER_STOP
	label_at(Label.new(),Vector2(82,45),"西湾港务所",19,"#80583d")
	label_at(heading,Vector2(78,77),"我的航程",44,"#294b40",true)
	add_child(cover);cover.position=Vector2(82,165);cover.size=Vector2(340,395);cover.texture=preload("res://art/watch_blue.jpg");cover.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;cover.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	label_at(latest,Vector2(475,165),"下一站",21,"#81583c")
	add_child(continuation);continuation.position=Vector2(475,214);continuation.size=Vector2(690,66);style(continuation,true)
	continuation.pressed.connect(func():selected.emit(current))
	label_at(detail,Vector2(476,300),"",18,"#4e6054")
	label_at(history_title,Vector2(475,372),"我答应过的事",24,"#354f43",true)
	add_child(entry_box);entry_box.columns=3;entry_box.position=Vector2(475,430);entry_box.add_theme_constant_override("h_separation",10);entry_box.add_theme_constant_override("v_separation",12)
	for i in NAMES.size():
		var b:=Button.new();style(b);b.text=KEYS[i]+"   "+NAMES[i];b.custom_minimum_size=Vector2(218,48)
		entry_box.add_child(b);rows.append(b);b.pressed.connect(func():selected.emit(i))
	add_child(close);close.position=Vector2(1008,65);close.size=Vector2(157,46);style(close);close.text="合上  Esc";close.pressed.connect(func():closed.emit())

func present(mask:int,done:bool,caption:String,pending_note:bool)->void:
	allowed=mask;current=8 if done else 7
	continuation.text="回车　"+caption
	if pending_note:
		detail.text="夜渡从蓝棚木阶起航。靠岸时，也可以听听街坊的托付。" if caption=="去蓝棚木阶" else "下次回来，仍能接着这一程走。"
	elif done:
		detail.text="已经接下的托付，可以从下方的航程记录回访。"
	else:
		detail.text="白帆港起雾了，山上的钟，也许能让船找到回家的路。"
	var any_record:=false
	for i in rows.size():
		rows[i].visible=(mask & (1<<i))!=0 and i!=current
		any_record=any_record or rows[i].visible
	history_title.visible=any_record
	show()
