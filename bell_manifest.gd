extends Control
# All geometry here is in the same 1280 × 720 design space as the freight board.
var state:Node
var ink:=Color("#233c3e")
var paper:=Color("#eee0bf")
var gold:=Color("#c09858")
var teal:=Color("#45786e")
var vermilion:=Color("#a45e45")
var font:=preload("res://harbour_fonts.gd").body()
var book:=preload("res://harbour_fonts.gd").headings()
var buttons:Array[Button]=[]
var contact_loss:=0.
var contact_copy:=""
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE;set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for i in 2:
		var b:=Button.new();add_child(b);buttons.append(b);b.position=Vector2(72,492+i*46);b.size=Vector2(370,37);b.focus_mode=Control.FOCUS_NONE;b.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
		for flavor in ["normal","hover","pressed"]:
			var box:=StyleBoxFlat.new();box.bg_color=teal if flavor=="normal" else teal.lightened(.18);box.border_color=Color("#315a54");box.set_border_width_all(1);b.add_theme_stylebox_override(flavor,box)
		b.add_theme_font_override("font",font);b.add_theme_font_size_override("font_size",17);b.add_theme_color_override("font_color",paper);b.pressed.connect(func():state.settle(i==1));b.hide()
func line(at:Vector2,words:String,px:int,c:Color,serif:=false)->void:draw_string(book if serif else font,at,words,HORIZONTAL_ALIGNMENT_LEFT,-1,px,c)
func seal(center:Vector2,r:float,tint:Color)->void:
	draw_arc(center,r,0,TAU,50,tint,1.6,true);draw_arc(center,r*.87,-1.2,4.2,43,tint,1.,true)
	var profile:=PackedVector2Array()
	for q:Vector2 in [Vector2(-.59,.29),Vector2(-.49,.20),Vector2(-.39,-.23),Vector2(-.27,-.41),Vector2(0,-.48),Vector2(.27,-.41),Vector2(.39,-.23),Vector2(.49,.20),Vector2(.59,.29),Vector2(-.59,.29)]:profile.append(center+q*r)
	draw_polyline(profile,tint,1.7,true);draw_circle(center+Vector2(0,r*.43),r*.075,tint,true);draw_arc(center+Vector2(0,-r*.5),r*.12,PI,TAU,12,tint,1.5,true)
func screen_strip(rect:Rect2)->void:
	draw_rect(rect,Color(.055,.112,.13,.80));draw_rect(Rect2(rect.position,Vector2(3,rect.size.y)),gold)
func _process(_dt:float)->void:
	if is_visible_in_tree():queue_redraw()

func read_contact()->void:
	if state.stage=="crane" and is_instance_valid(state.rig) and state.rig.phase=="landed":
		var rig=state.rig
		contact_loss=state.port_impact_loss()
		if rig.gentle:contact_copy="正中布垫"
		elif rig.over_truck_bed(state.freight.global_position):contact_copy="撞上车板"
		elif rig.alignment<=1.22:contact_copy="擦到垫边"
		else:contact_copy="撞上石台"
func refresh()->void:
	set_process(state.stage=="crane" and not state.pause_panel)
	read_contact()
	var issue:bool=state.stage=="ledger" and not state.pause_panel
	buttons[0].visible=issue;buttons[1].visible=issue and not state.previously_paid
	buttons[0].text="E　收下运费，去码头" if not state.previously_paid else "E　去码头"
	buttons[1].text="Q　留 12 枚给帆匠，缝永久货毡"
	queue_redraw()
func crane_key(at:Vector2,w:float,text:String)->void:
	var rect:=Rect2(at,Vector2(w,28.))
	draw_rect(rect,Color("#e4cc99"))
	draw_rect(Rect2(at+Vector2(0,25),Vector2(w,3)),Color("#9f8459"))
	draw_string(font,at+Vector2(0,21),text,HORIZONTAL_ALIGNMENT_CENTER,w,17,ink)

func crane_prompt()->void:
	var rig=state.rig
	var at:=Vector2(32.,size.y-79.)
	if rig.phase=="carry":
		var point:Vector3=rig.landing_sight.position
		var drift:float=(point-rig.pad).dot(rig.axis)
		var over_core:=Vector2(point.x-rig.pad.x,point.z-rig.pad.z).length()<=float(rig.CORE)
		var hint_at:=at+Vector2(13,9)
		var key:="空格" if over_core else ("D" if drift<0. else "A")
		var callout:="对准了，脱钩" if over_core else ("向布垫移钩" if absf(drift)>1.5 else "轻移，收住摆幅")
		screen_strip(Rect2(at,Vector2(296 if over_core else 400,48)))
		if not over_core:
			draw_line(at+Vector2(292,11),at+Vector2(292,37),gold)
			line(at+Vector2(305,31),"空格  脱钩",16,Color("#d1d7c5"))
		if rig.gust_wait<=.65:
			var wind_words:="阵风将至" if rig.gust_wait>0. else "阵风"
			wind_words+=" →" if rig.gust_force>0. else " ←"
			screen_strip(Rect2(at+Vector2(0,-31),Vector2(108,27)))
			line(at+Vector2(11,-12),wind_words,15,Color("#f4cd88"))
		crane_key(hint_at,49.,key)
		line(at+Vector2(74,31),callout,18,paper)
		# The small marker reads the exact projected contact painted on the ground.
		var middle:=at+Vector2(246,25)
		draw_line(middle-Vector2(32,0),middle+Vector2(32,0),Color("#889a8d"),2.,true)
		draw_rect(Rect2(middle-Vector2(6,5),Vector2(12,10)),Color("#8bc4a8"),false,1.5)
		var marker:=middle+Vector2(clampf(drift/float(rig.CORE)*6.,-31.,31.),0)
		draw_line(marker-Vector2(0,8),marker+Vector2(0,8),Color("#ffe9ad") if over_core else gold,2.,true)
		return
	if rig.phase in ["landed","recover","mount"]:
		if rig.phase=="landed":read_contact()
		if rig.phase=="mount" and (rig.gentle or state.port_tackle.elapsed>=1.8):return
		var verdict:="铜钟无损" if rig.gentle else "完整度 −%.1f"%contact_loss
		var lead:="正在收钩回车" if rig.phase=="recover" else ("工班接钟" if rig.phase=="mount" else contact_copy)
		var left:=font.get_string_size(lead,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+28.
		var right:=font.get_string_size(verdict,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+27.
		screen_strip(Rect2(at,Vector2(left+right,43)))
		draw_rect(Rect2(at,Vector2(left,43)),teal if rig.gentle else Color("#86513b"))
		line(at+Vector2(13,28),lead,18,paper)
		line(at+Vector2(left+13,28),verdict,18,paper)
		return
	var words:="工班已挂牢，正在起吊" if rig.phase=="lift" else "已脱钩"
	var w:=font.get_string_size(words,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+36.
	screen_strip(Rect2(at,Vector2(w,43)))
	line(at+Vector2(16,28),words,18,paper)
func _draw()->void:
	if not is_instance_valid(state):return
	if state.stage=="crane" and not state.pause_panel and is_instance_valid(state.rig):
		crane_prompt()
		return
	if state.stage=="listen" and not state.pause_panel:
		cup_score()
		return
	if state.stage=="ledger" and not state.pause_panel:
		var rect:=Rect2(42,100,441,498)
		draw_rect(Rect2(rect.position+Vector2(5,7),rect.size),Color(.08,.13,.11,.28));draw_rect(rect,paper);draw_rect(Rect2(52,110,421,478),gold,false,1.)
		draw_rect(Rect2(52,110,421,9),teal);seal(Vector2(418,166),30.,vermilion)
		line(Vector2(73,151),"西湾港务所   /   迁居签收",15,teal);line(Vector2(72,201),"第一声港钟",38,ink,true)
		draw_line(Vector2(72,221),Vector2(447,221),gold,1.1)
		line(Vector2(74,253),"铸钟山   →   双路岭   →   白帆港",19,ink)
		var grade:String="完整" if state.hp>=90 else ("轻微破损" if state.hp>=60 else "严重损坏")
		line(Vector2(74,289),"铜钟交验    %d / 100    %s"%[roundi(state.hp),grade],17,ink)
		line(Vector2(74,323),"听钟靠岸    "+("领港船与渡工家船" if state.learned else "领港船"),17,ink)
		line(Vector2(74,356),"铸钟山       "+("学徒听见信号，第二篮已落地" if state.blessing else "学徒还在等第二篮的信号"),17,ink)
		draw_line(Vector2(72,377),Vector2(447,377),gold,1.)
		line(Vector2(74,419),"本单运费",20,ink,true);line(Vector2(290,422),("已入账" if state.previously_paid else "%d 枚"%state.fare(state.hp,state.learned,state.rigging_repaired)),27,teal,true)
		line(Vector2(74,457),"港口赠你一处货栈。运粮或送面包到窑口，每单分红 2 枚。",13,ink)
		return
	if state.stage in ["berthing","dock"] and not state.pause_panel:return
	if state.return_trip and state.stage=="drive" and not state.pause_panel:
		var drawing_wind:bool=state.tailwind>.65
		screen_strip(Rect2(28,23,159 if drawing_wind else 127,38))
		if drawing_wind:line(Vector2(137,49),"借风",14,gold)
		line(Vector2(41,50),"%d km/h"%roundi(absf(state.speed)*3.6),20,paper)
		return
	var header_w:=436. if state.stage=="drive" else 395.
	screen_strip(Rect2(28,22,header_w,81));seal(Vector2(64,62),24.,Color("#e6cd8b"))
	if state.stage=="drive" and not state.pause_panel:
		line(Vector2(362,81),"Tab 路单",14,Color("#dcceaa"))
	for label:Label in [state.ledger,state.controls]:
		if label==state.controls and not preload("res://route_action_hint.gd").single_key(label.text).is_empty():continue
		if label.text.is_empty() or (label==state.ledger and preload("res://harbour_speech.gd").speaker_split(label.text)>0):continue
		var px:=label.get_theme_font_size("font_size")
		var width:=minf(1224.,label.get_theme_font("font").get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x+44.)
		var body:=Rect2((size.x-width)*.5,label.position.y+2.,width,label.size.y-4.)
		draw_rect(body,Color("#162e32ed") if label==state.ledger else Color("#183638d9"))
		if label==state.ledger:
			draw_rect(Rect2(body.position,Vector2(3,body.size.y)),gold)
	if state.stage=="drive":
		var x:=97.;var y:=94.;var width:=header_w-87.
		draw_line(Vector2(x,y),Vector2(x+width,y),Color("#798a7c"),2.)
		draw_line(Vector2(x,y),Vector2(x+width*clampf(state.pos.x/state.END,0.,1.),y),gold,2.)
func cup_score()->void:
	var assisting:bool=state.lesson_assist and state.answer_time>=0.
	if state.answer_time>=0. and not assisting:return
	var copying:bool=not assisting and state.age>=3.3
	var beat_clock:float=state.cup_demo_time()
	var width:=580. if copying else 242.
	var at:=Vector2((size.x-width)*.5,size.y-80.)
	screen_strip(Rect2(at,Vector2(width,43)))
	var status: String = "一起敲" if assisting else ("轮到你" if copying else "听杯声")
	line(at+Vector2(14,28),status,17,paper)
	for i in 3:
		var point:=at+Vector2(98.+i*29.,21.)
		var sounded:bool=copying and i<state.lesson_hits
		var demo:bool=not copying and beat_clock>=[0.,.38,1.04][i] and beat_clock<[.24,.62,1.81][i]
		var tint:=Color("#ffe4a2") if sounded or demo else Color("#889b8c")
		if i<2:draw_circle(point,4.8,tint,true,-1,true)
		else:
			draw_line(point,point+Vector2(38,0),tint,5.,true)
			if copying and state.lesson_hits==2 and state.lesson_hold>=0.:
				var progress:=clampf((state.age-state.lesson_hold)/.42,0.,1.)
				draw_line(point,point+Vector2(38.*progress,0),Color("#ffdc87"),6.,true)
		if copying and i==state.lesson_hits:
			draw_line(point+Vector2(-5,10),point+Vector2(38 if i==2 else 5,10),gold,1.8,true)
	if not copying:return
	crane_key(at+Vector2(219,7),48.,"空格")
	var press: String = "轻敲" if state.lesson_hits<2 else ("松开" if state.lesson_hold>=0. and state.age-state.lesson_hold>=.42 else "按住")
	line(at+Vector2(280,28),press,18,paper)
	draw_line(at+Vector2(341,10),at+Vector2(341,33),gold)
	line(at+Vector2(361,28),"R  再听　　 E  一起敲",17,paper)
