extends Control

const INK:=Color("#112930f4")
const CREAM:=Color("#fff0d2")
const BRASS:=Color("#e8bd76")
const SEA:=Color("#a3d5ce")
var body:=preload("res://harbour_fonts.gd").body()
var head:=preload("res://harbour_fonts.gd").headings()
var job
var speaker:=""
var line:=""
var heading:=""
var tip:=""
var counter:=""
var cinematic:=false
var loading_lamp:=false
var lamp_waybill:=false
var receiving_fare:=false
var receiving_bread:=false
var footer:=""

func _ready()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE

func update_view()->void:
	var n=job
	loading_lamp=n.stage=="sail" and n.lamp_landing_age>=0.
	lamp_waybill=n.stage=="sail" and n.works==2 and not n.letter_is_current() and not n.worker_aboard
	receiving_bread=n.port==3 and n.bread_delivered and n.message_left>0. and n.note.contains("捎货费") and absf(n.speed)<1.8
	cinematic=receiving_bread or loading_lamp or n.stage in ["lighting","winch"] or n.lamp_offer
	visible=n.harbor_bell and not n.harbour_charter.visible and not n.chart.large and n.stage in ["sail","winch","lighting"]
	receiving_fare = visible and n.fare_scene and n.fare_scene.landing and n.fare_scene.age >= 0. and absf(n.speed)<1.15
	footer=""
	if not visible:
		if n.chart.large and n.harbor_bell and n.stage=="sail":
			for control in [n.title,n.task,n.deck,n.guide,n.action]:control.hide()
		return
	heading=n.task.text
	tip=""
	speaker=""
	line=""
	counter=""
	if n.stage=="lighting":
		heading="蓝棚木阶亮灯了"
		if n.ceremony<2.0:speaker="伊娅";line="我来引火。你扶住灯座。"
		elif n.ceremony<3.9:speaker="船夫";line="看，最下面那级台阶也照到了。"
		else:speaker="窑工";line="这下晚班散了，也有地方上岸了。"
	elif n.stage=="winch":
		heading="把陶灯放上石座";tip=n.rig.hint if is_instance_valid(n.rig) else ""
		if is_instance_valid(n.rig) and n.rig.phase=="carry":counter="A D  移吊车     空格  脱钩"
	elif n.stage=="sail":
		var story:bool=n.works<=2 or n.worker_aboard or (n.works==3 and not n.worker_signed)
		if n.letter_is_current():heading="接过木阶上的家书" if n.letter_stage==0 else "把家书捎给双灯窑"
		elif n.worker_aboard:heading="送晚班窑工回家";counter="船资  8 枚"
		elif n.works==2:heading="把陶灯送回蓝棚木阶"
		elif n.fruit_reserved:heading="把果箱送到双灯窑"
		elif n.bread_loaded:heading="把面包送到双灯窑"
		elif n.works==1:heading="去双灯窑取陶灯"
		elif n.works==0 and n.seats.is_empty() and not n.bread_loaded and not n.fruit_reserved:heading="去双灯窑见窑工"
		elif n.works==3 and not n.worker_signed:
			heading="蓝棚木阶已亮灯" if not n.hailed_worker and n.port!=3 else "双灯窑有人等船"
		if n.lamp_offer and n.works==0:
			speaker="窑工";line="昨晚我在木阶上踩空了。这盏灯刚烧好，能帮我带过去吗？"
			if n.lamp_accept_ready():tip="E  带上陶灯       划走可暂时离开"
		elif n.message_left>0. and not n.note.is_empty():
			var split_at:int=n.note.find("：")
			if split_at>0 and split_at<=5:
				speaker=n.note.left(split_at);line=n.note.substr(split_at+1).trim_prefix("「").trim_suffix("」")
			elif lamp_waybill and n.note=="向前划行，海螺便会再次共鸣":
				tip="再划 %d 米，海螺就能响了"%ceili(maxf(0.,.99-n.pulse_charge)*12.)
			else:line=n.note
		elif n.first_passenger_waiting() and n.pos.distance_to(n.BERTH)<7. and not n.hailed_worker:
			tip="空格  鸣螺问问对岸"
		elif n.action.visible:tip=n.action.text
		if tip=="" and line=="" and n.works==2 and n.pos.distance_to(n.BERTH)>6. and not n.used_echo and n.pulse_charge>=.99:tip="空格  吹海螺问路"
		if tip=="" and line=="" and n.time<7. and story and n.works!=2:tip="W  划船     A D  掌舵     S  减速"
		if not story and n.deck.visible and counter=="":counter=n.deck.text
		if n.works==3 and n.worker_signed and n.seats.is_empty() and not n.worker_aboard and not n.letter_is_current() and not n.fruit_reserved and not n.bread_loaded and n.pos.distance_to(n.BERTH)<5.2 and n.grain_status==0 and n.mirror_age<0.:
			heading="蓝棚木阶"
			counter="已送 %d 班　·　钱袋 %d 枚"%[n.paid_crossings,n.available_funds]
			if line=="" and not n.mirror_built:tip="Q  看共建铭，给外弯装一面照礁镜"
		if receiving_bread:
			line=line.get_slice("　捎货费",0)
			tip=""
		if n.watching_mirror():tip="";counter=""
		if n.bread_loaded and n.port==3 and absf(n.speed)<2.6 and not n.letter_is_current() and not n.fruit_reserved:tip="E  靠岸交面包"
	if n.first_lamp_crossing() and not loading_lamp and not n.lamp_offer and line.is_empty():
		if n.closing_on_lamp_berth():tip="S  收桨减速"
		elif (n.works==2 and n.pos.distance_to(n.BERTH)<5.2 or n.works<2 and n.port==3) and absf(n.speed)<2.6:
			tip=n.action.text if n.action.visible else ""
		elif n.works==2 and n.used_echo and tip.begins_with("空格"):tip=""
		elif n.walked<2. and n.works==0:tip="W  划船     A D  掌舵"
	if n.fare_scene and n.fare_scene.landing and n.fare_scene.age<0. and n.works==3 and n.paid_crossings==1 and n.can_board_mountain_truck() and not n.letter_is_current() and absf(n.speed)<1. and line.is_empty() and not n.mirror_built and n.grain_status==0:
		tip="E  系船，去东岸货场"
	if n.fare_scene and n.fare_scene.active():
		cinematic=true;heading="窑工到家了" if n.fare_scene.landing else "末班船上的第一位客人";speaker="窑工";line=n.fare_scene.subtitle();tip="";counter="船资到账　＋8 枚" if n.fare_scene.landing else ""
	if receiving_fare:
		cinematic=true
		tip=""
		if not n.fare_scene.first:
			line=""
	for control in [n.title,n.task,n.deck,n.guide,n.action]:control.hide()
	if not cinematic and not n.watching_kiln():
		footer="F　回铸钟山" if n.can_board_mountain_truck() else "Tab　航图"
	queue_redraw()

func label(at:Vector2,caption:String,type:Font,px:int,tint:Color)->void:
	draw_string(type,at,caption,HORIZONTAL_ALIGNMENT_LEFT,-1,px,tint)

func draw_lamp_waybill(left:Vector2)->void:
	var width:=maxf(237.,head.get_string_size(heading,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x+86.)
	draw_rect(Rect2(left,Vector2(width,76)),INK)
	draw_line(left+Vector2(1,1),left+Vector2(1,75),BRASS,2.,true)
	var lamp:=left+Vector2(34,37)
	for side in [-1.,1.]:
		var angle:=0. if side>0. else PI
		draw_arc(lamp+Vector2(side*9.,-3.),6.,angle-PI*.52,angle+PI*.52,12,BRASS,1.4,true)
	var outline:=PackedVector2Array([Vector2(-3,-13),Vector2(3,-13),Vector2(7,-10),Vector2(9,-3),Vector2(10,3),Vector2(7,8),Vector2(4,10),Vector2(5,13),Vector2(-5,13),Vector2(-4,10),Vector2(-7,8),Vector2(-10,3),Vector2(-9,-3),Vector2(-7,-10)])
	for i in outline.size():outline[i]+=lamp
	draw_colored_polygon(outline,Color("#bd7953"))
	draw_arc(lamp+Vector2(0,-15),2.,0.,TAU,10,BRASS,1.3,true)
	for j in [-1.,0.,1.]:draw_line(lamp+Vector2(j*4.,-7),lamp+Vector2(j*4.,-3),INK,1.7,true)
	draw_line(lamp+Vector2(-8,2),lamp+Vector2(8,2),SEA,2.1,true)
	draw_line(left+Vector2(60,17),left+Vector2(60,60),Color("#536967"),1.,true)
	label(left+Vector2(75,28),"双灯窑交运",body,15,SEA)
	label(left+Vector2(74,58),heading,head,23,CREAM)

func draw_coin_receipt(age:float,amount:int,kind:String)->void:
	var opacity:=smoothstep(.56,.86,age)*(1.-smoothstep(3.22,4.10,age))
	if opacity<=0.:return
	var origin:=Vector2(30.,27.+6.*(1.-opacity))
	var panel:=Color(INK,opacity*.93)
	var gold:=Color(BRASS,opacity)
	draw_rect(Rect2(origin,Vector2(157,38)),panel)
	draw_line(origin+Vector2(1,2),origin+Vector2(1,36),gold,2.)
	var coin:=origin+Vector2(19,19)
	draw_circle(coin,7.5,gold,true)
	draw_line(coin-Vector2(3,2),coin+Vector2(3,2),panel,1.5,true)
	label(origin+Vector2(36,25),kind,body,17,Color(CREAM,opacity))
	label(origin+Vector2(91,26),"+%d 枚"%amount,head,20,gold)

func _draw()->void:
	if receiving_fare:
		draw_coin_receipt(job.fare_scene.age,8,"船资")
	elif receiving_bread:
		draw_coin_receipt(5.5-job.message_left-1.35,job.bread_fare,"捎货费")
	elif job.first_lamp_crossing() and not loading_lamp and not job.lamp_offer:
		var left:=Vector2(30,28)
		var width:=maxf(221.,head.get_string_size(heading,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+73.)
		draw_rect(Rect2(left,Vector2(width,45)),INK)
		draw_rect(Rect2(left,Vector2(3,45)),BRASS)
		var c:=left+Vector2(27,24)
		if job.works==2:
			draw_arc(c,8.,0.,PI,16,BRASS,1.8,true)
			draw_line(c-Vector2(9,0),c+Vector2(9,0),BRASS,1.7,true)
			draw_arc(c+Vector2(2,-5),3.,PI,TAU,10,SEA,1.7,true)
		else:
			for dx in [-5.,5.]:
				draw_line(c+Vector2(dx,6),c+Vector2(dx,-5),SEA,2.,true)
				draw_circle(c+Vector2(dx,-6),2.8,BRASS,true)
		label(left+Vector2(52,30),heading,head,21,CREAM)
	elif lamp_waybill and not loading_lamp:
		draw_lamp_waybill(Vector2(30,30))
	elif not job.watching_kiln() and not job.watching_mirror() and not loading_lamp:
		var left:=Vector2(30,30)
		var w:=maxf(258.,head.get_string_size(heading,HORIZONTAL_ALIGNMENT_LEFT,-1,23).x+82.)
		draw_rect(Rect2(left,Vector2(w,76)),INK)
		draw_rect(Rect2(left,Vector2(4,76)),BRASS)
		var emblem:=left+Vector2(36,39)
		draw_arc(emblem,17,0,TAU,40,BRASS,1.2,true)
		for i in 3:
			var a:=Vector2(-10+i*7.,4)
			draw_line(emblem+a,emblem+a+Vector2(0,-6-i*2),SEA,2,true)
		draw_polyline(PackedVector2Array([emblem+Vector2(-11,6),emblem+Vector2(-4,9),emblem+Vector2(4,9),emblem+Vector2(11,6)]),BRASS,1.7,true)
		label(left+Vector2(66,25),"白帆港    /    夜渡",body,15,SEA)
		label(left+Vector2(65,58),heading,head,23,CREAM)
		if not counter.is_empty():
			var span:=body.get_string_size(counter,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x+26.
			draw_rect(Rect2(left+Vector2(0,80),Vector2(span,31)),INK)
			label(left+Vector2(13,102),counter,body,16,CREAM)
	var bottom:=size.y-48.
	if not tip.is_empty() and not loading_lamp and not receiving_bread:
		var tw:=body.get_string_size(tip,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+38.
		var p:=Vector2((size.x-tw)*.5,bottom-35.)
		draw_rect(Rect2(p,Vector2(tw,37)),INK)
		label(p+Vector2(19,25),tip,body,19,CREAM)
		bottom-=49.
	if not line.is_empty():
		var sx:=body.get_string_size(speaker,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+22. if speaker!="" else 0.
		var width:=body.get_string_size(line,HORIZONTAL_ALIGNMENT_LEFT,-1,21).x+sx+44.
		var p:=Vector2((size.x-width)*.5,bottom-48.)
		draw_rect(Rect2(p,Vector2(width,48)),INK)
		draw_rect(Rect2(p,Vector2(3,48)),BRASS)
		if speaker!="":label(p+Vector2(18,31),speaker,head,18,BRASS)
		label(p+Vector2(20+sx,32),line,body,21,CREAM)
	if not footer.is_empty():
		var x:=size.x-133.
		draw_rect(Rect2(x,size.y-48.,106,29),INK)
		label(Vector2(x+11,size.y-28.),footer,body,15,SEA)

