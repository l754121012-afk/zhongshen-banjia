extends Control
## A spoken line inherits its source label's visibility, location and lifetime.
const Fonts = preload("res://harbour_fonts.gd")
const PAPER := Color("#f6ecd5")
const INK := Color("#283d39")
const RULE := Color("#baa274")
const TEAL := Color("#305952")
const HIGH:=preload("res://audio/girl_call.wav")
const LOW:=preload("res://audio/founder_call.wav")
const REED:=preload("res://audio/ferryman_call.wav")
var murmur:=AudioStreamPlayer.new()
var source:Label
var body:=Label.new()
var signature:=Label.new()
var last_line:=""
var page:=Rect2()
var tab:=Rect2()

# Character names are authored by the scene, while control hints and ledger
# entries can also contain colons. Leave those on their original surface.
const SPEAKERS := ["女孩","师傅","山脚工人","学徒","帆匠","老渡工","渡工","铜匠","渡工女儿","领港人","船夫","灯匠","祭司","酒农","粮站管事","码头工","米拉","面包师伊娅","伊娅","琴师","渠匠","泉女","守桥人","守塔人","窑工","园工","工头","牧人","跑堂","果农","磨坊跑腿","面具匠"]

static func speaker_split(words:String)->int:
	var at:=words.find("：")
	if at<1 or at>7 or words.contains("\n") or words.find("：",at+1)>=0:return -1
	return at if words.left(at) in SPEAKERS else -1

static func bind(label:Label)->void:
	var sheet=new()
	sheet.source=label
	label.add_child(sheet)

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	process_priority=99
	add_child(murmur);murmur.volume_db=-13.
	for item in [body,signature]:
		add_child(item)
		item.mouse_filter=Control.MOUSE_FILTER_IGNORE
	body.add_theme_font_override("font",Fonts.body())
	body.add_theme_font_size_override("font_size",22)
	body.add_theme_color_override("font_color",INK)
	body.add_theme_constant_override("line_spacing",4)
	body.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	signature.add_theme_font_override("font",Fonts.headings())
	signature.add_theme_font_size_override("font_size",17)
	signature.add_theme_color_override("font_color",PAPER)

# Short two-line remarks read better when the speaker gets to finish a clause.
func break_at_pause(words:String,font:Font,room:float)->String:
	var natural:=font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
	if natural<=room or natural>room*1.9:return words
	var between:=-1
	var best:=INF
	for i in range(1,words.length()-1):
		var punctuation:=words[i]
		if punctuation not in ["。","！","？","，","；"]:continue
		var left:=font.get_string_size(words.left(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
		var right:=font.get_string_size(words.substr(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
		if maxf(left,right)>room or minf(left,right)<natural*.28:continue
		var cost:=absf(left-right)+(28. if punctuation=="，" else 0.)
		if cost<best:between=i+1;best=cost
	if between<0:return words
	return words.left(between)+"\n"+words.substr(between)

func _process(_dt:float)->void:
	if not source.is_visible_in_tree():return
	var words:=source.text
	if words!=last_line:
		last_line=words
		var split:=speaker_split(words)
		var attributed:=split>0
		source.self_modulate.a=0. if attributed else 1.
		visible=attributed
		if attributed:
			signature.text=words.left(split)
			var speaker:String=signature.text
			if speaker in ["女孩","渡工女儿","泉女","米拉","伊娅","学徒","面包师伊娅"]:murmur.stream=HIGH
			elif speaker in ["老渡工","船夫","渡工","领港人","牧人","守塔人","琴师","跑堂"]:murmur.stream=REED
			else:murmur.stream=LOW
			murmur.pitch_scale=.88+.034*(absi(speaker.hash())%8)+.012*(absi(words.hash())%4)
			murmur.play()
			var spoken:=words.substr(split+1).strip_edges()
			if spoken.begins_with("「") and spoken.ends_with("」"):
				spoken=spoken.substr(1,spoken.length()-2)
			var typeface:=Fonts.body()
			var limit:=minf(790.,get_viewport_rect().size.x-110.)
			var room:=maxf(1.,limit-49.)
			spoken=break_at_pause(spoken,typeface,room)
			body.text=spoken
			var measured:=typeface.get_multiline_string_size(spoken,HORIZONTAL_ALIGNMENT_LEFT,-1,22).x
			var width:=clampf(measured+53.,minf(limit,354.),limit)
			if measured>room and fmod(measured,room)<88.:
				var lines:=ceilf(measured/room)
				width=clampf(49.+ceilf(measured/lines*1.12),minf(limit,510.),limit)
			var extent:=typeface.get_multiline_string_size(spoken,HORIZONTAL_ALIGNMENT_LEFT,width-49.,22)
			var height:=ceilf(extent.y)+24.
			body.size=Vector2(width-49.,height-15.)
			page=Rect2(0,0,width,height)
			body.position=Vector2(25,9)
			signature.reset_size()
			tab=Rect2(15,-24,signature.size.x+30.,28)
			signature.position=tab.position+Vector2(15,1)
			queue_redraw()
	if visible and page.size.x>0.:
		global_position=Vector2(roundf((get_viewport_rect().size.x-page.size.x)*.5),roundf(source.global_position.y+minf(0.,45.-page.size.y)))

func _draw()->void:
	if page.size.x<=0.:return
	draw_rect(Rect2(page.position+Vector2(2,4),page.size),Color("#1e302e68"))
	draw_rect(page,PAPER)
	draw_rect(Rect2(0,page.size.y-3.,page.size.x,3.),RULE)
	draw_line(Vector2(9,8),Vector2(9,page.size.y-9),Color("#b95942"),2.,true)
	draw_line(Vector2(page.size.x-9,8),Vector2(page.size.x-9,page.size.y-9),Color("#d6c7a8"),1.,true)
	draw_rect(tab,TEAL)
	draw_rect(Rect2(tab.position+Vector2(0,tab.size.y-2),Vector2(tab.size.x,2)),RULE)
