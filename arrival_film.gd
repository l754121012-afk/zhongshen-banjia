extends CanvasLayer

const Fonts=preload("res://harbour_fonts.gd")
var host:Node3D
var camera:Camera3D
var original:Transform3D
var previous_mode:Node.ProcessMode
var layers:Array[CanvasLayer]=[]
var signs:Array[Label3D]=[]
var beats:Array
var index:=0
var age:=0.
var subtitle:=Label.new()
var prompt:=Label.new()
var curtain:=ColorRect.new()
var gesture:Node3D
var rest:=Vector3.ZERO
var prop:Node3D
var prop_rest:Transform3D
var leaving:=false
var exit_age:=0.
var setting:=""
var elapsed:=0.
var last_accept:=-2.
var foley:=AudioStreamPlayer.new()
var cue_fired:=false
var returned:=false

static func play(world:Node3D,key:String,view:Camera3D,shots:Array)->bool:
	var seen:Dictionary=world.get_meta("arrival_history",{})
	if seen.has(key) or world.has_node("ArrivalFilm"):return false
	seen[key]=true;world.set_meta("arrival_history",seen)
	var film=new()
	film.setting=key;film.name="ArrivalFilm";film.host=world;film.camera=view;film.beats=shots
	world.add_child(film)
	return true

func _ready()->void:
	layer=90;process_mode=Node.PROCESS_MODE_ALWAYS
	add_child(foley);foley.volume_db=-15.
	original=camera.global_transform
	previous_mode=host.process_mode
	for child in host.find_children("*","CanvasLayer",true,false):
		if child!=self and child.visible:layers.append(child);child.hide()
	for sign_node:Label3D in host.find_children("*","Label3D",true,false):
		if sign_node.is_visible_in_tree():signs.append(sign_node);sign_node.hide()
	host.process_mode=Node.PROCESS_MODE_DISABLED
	for edge in [0.,1.]:
		var bar:=ColorRect.new();add_child(bar);bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
		bar.color=Color("#11191b");bar.anchor_top=edge;bar.anchor_bottom=edge;bar.anchor_right=1.
		bar.offset_top=-105. if edge else 0.;bar.offset_bottom=0. if edge else 42.
	for item in [subtitle,prompt]:
		add_child(item);item.anchor_top=1.;item.anchor_bottom=1.;item.anchor_right=1.
		item.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		item.add_theme_font_override("font",Fonts.body());item.mouse_filter=Control.MOUSE_FILTER_IGNORE
	preload("res://harbour_speech.gd").bind(subtitle)
	subtitle.offset_top=-92.;subtitle.offset_bottom=-52.;subtitle.add_theme_font_size_override("font_size",24)
	prompt.offset_top=-47.;prompt.offset_bottom=-8.;prompt.add_theme_font_size_override("font_size",16);prompt.modulate=Color("#cfbea0")
	add_child(curtain);curtain.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);curtain.mouse_filter=Control.MOUSE_FILTER_IGNORE
	curtain.color=Color("#101719")
	begin_shot()

func reset_cast()->void:
	if gesture:gesture.rotation=rest
	if prop:prop.transform=prop_rest

func begin_shot()->void:
	reset_cast()
	prop=null
	if beats[index].size()>5:
		prop=beats[index][5]
		prop_rest=prop.transform
	var actor:Node3D=beats[index][0]
	gesture=actor.get_node_or_null("ArmR");age=0.;cue_fired=false
	if gesture:rest=gesture.rotation
	subtitle.text=beats[index][3];prompt.text="Esc　略过这段" if index==0 else ""
	frame_shot()

func frame_shot()->void:
	var beat:Array=beats[index]
	var focus:Vector3=beat[0].global_position+Vector3.UP*float(beat[1])
	var approach:=smoothstep(0.,3.8,age)
	camera.global_position=focus+Vector3(beat[2])*(1.-.075*approach)
	camera.look_at(focus)
	if gesture:gesture.rotation.x=rest.x-.65*sin(PI*approach)
	if prop:
		var motion:String=beats[index][6]
		prop.transform=prop_rest
		match motion:
			"stall":prop.rotation.x+=.38*sin(age*4.)*exp(-age*1.5)
			"shunt":prop.position.x+=.5*smoothstep(.3,1.25,age)-.16*smoothstep(1.25,1.55,age)
			"rock":prop.rotation.z+=.035*sin(age*2.)
			"beacon":prop.rotation.y+=age*.51
			"breathe":prop.scale=prop_rest.basis.get_scale()*(1.+.075*sin(PI*approach))

func _process(dt:float)->void:
	if leaving:
		exit_age+=dt
		if not returned and exit_age>=.24:
			returned=true;reset_cast();camera.global_transform=original
			for item in get_children():
				if item is Control and item!=curtain:item.hide()
			for l in layers:l.show()
			for s in signs:s.show()
		curtain.modulate.a=1.-smoothstep(.24,.65,exit_age) if returned else smoothstep(0.,.24,exit_age)
		if exit_age>=.65:
			host.process_mode=previous_mode
			hide();set_process(false);set_process_input(false);queue_free()
		return
	elapsed+=dt;age+=dt;frame_shot()
	if not cue_fired and age>=1.2:
		cue_fired=true
		var cue:String={"lens1":"buckle","mill0":"wind","stove1":"zephyr_oven","letter0":"letter_fold","grain0":"blue_quay_rope","ferry0":"styx_chord","breakfast0":"quay_feast","deep0":"styx_depth","optics0":"clay_answer","lantern0":"blue_quay_clay"}.get(setting+str(index),"")
		if not cue.is_empty():
			foley.stream=load("res://audio/"+cue+".wav");foley.play()
	curtain.modulate.a=(1.-smoothstep(0.,.28,age)) if index==0 else 0.
	var read_seconds:=maxf(4.2,1.1+subtitle.text.length()/6.0)
	if index+1<beats.size() and age>=read_seconds:index+=1;begin_shot()
	elif age>=1.2:
		prompt.text=("E　"+str(beats[index][4])) if index+1==beats.size() else "E　下一句　　　 Esc　略过这段"

func _input(event:InputEvent)->void:
	if event is InputEventKey or event is InputEventMouseButton:
		get_viewport().set_input_as_handled()
		if leaving or not event is InputEventKey or not event.pressed or event.echo:return
		if event.keycode==KEY_ESCAPE:leaving=true
		if event.keycode==KEY_E:
			var deliberate:=elapsed-last_accept>.5
			last_accept=elapsed
			if deliberate and age>=1.2:
				if index+1==beats.size():leaving=true
				else:
					index+=1;begin_shot()

static func mill(j)->void:
	var close:=Vector3(2.9,1.3,3.8)
	if j.has_method("build_berth"):
		play(j,"stove",j.cam,[
			[j.dock_basket,.1,Vector3(-4.5,2.,4.).rotated(Vector3.UP,TAU*5./6.),"蓝棚的晚班快开工了，灶台还冷着。"],
			[j.freight,.66,Vector3(-2.1,1.35,3.),"伊娅：昨晚我收摊，夜班那帮人才下工。一个个扒着窗户闻，怪叫人难受的。"],
			[j.land.apprentice,1.18,close,"伊娅：得，把炉子搬他们跟前去。你抬那头，我护着火。","走到炉边"]])
	else:
		play(j,"mill",j.cam,[
			[j.land.blades,.0,Vector3(-10,2.4,13),"山顶的磨坊。风叶动了一下，又停住了。" if j.prior_level==0 else "磨坊主又在等西湾的风。","",j.land.blades,"stall"],
			[j.freight,.68,Vector3(-2.4,1.25,3.3),"米拉：山上扇叶一动不动。到了山脚，嘿，这口袋倒自己鼓起来了！","",j.freight,"breathe"],
			[j.land.apprentice,1.12,close,"米拉：你上山捎它一程？经过风口把袋撑开，咱也叫这风替人磨回麦。","看看风囊"]])

static func dock(j)->void:
	if j.blue_focus:
		if j.table_inn and j.table_crew and j.public_quay:
			play(j,"communal_breakfast",j.cam,[[j.public_quay.feast,.8,Vector3(-4.5,2.9,-6.),"工头：坐啊，凳子往边上挪挪就够。木阶这么宽，怕添你一双筷子？","走向木台"]])
			return
		var point:Node3D=j.community.basket if j.community and j.meal_stock>0 else j.courier
		var loaf:bool=j.community!=null and j.meal_stock>0
		var request:="客舍和工班都等着吃早饭。先给哪桌送去？"
		if j.table_inn:request="伊娅：客舍那桌已经吃上了。工班的这一篮还给你留着呢。"
		elif j.table_crew:request="伊娅：工班那桌都在擦嘴了。客舍那篮还温着，劳你跑一趟。"
		play(j,"breakfast" if loaf else "quay",j.cam,[
			[point,.7,Vector3(-4.5,3.4,6.).rotated(Vector3.UP,PI),"昨夜运来的粮，今天烤成了第一篮面包。" if loaf else "船快开了，木阶边还有人等着。"],
			[j.courier,.95,Vector3(2.8,2.2,4.9),request if loaf else "到临水木台去，听听街坊怎么说。","走向木台"]])
	else:
		play(j,"lens",j.cam,[
			[j.design.tower_beacon,.0,Vector3(-14,5,17),"守塔人：入夜前，北岬得亮起来。"],
			[j.jewel,.45,Vector3(2.6,1.8,4.),"船夫：再来一下……行了行了，别使劲！再推就该赔人家栏杆了。","",j.lens_cart,"shunt"],
			[j.weight_cart,.48,Vector3(3.4,3.6,5.1),"船夫：那块铁能压住金盘。你推铁，我在这头看栏杆。","进仓帮忙"]])

static func night(j)->void:
	if j.quay_welcome!="" and j.beacon_unlocked:
		play(j,"north_lit",j.cam,[
			[j.traffic.light_root,0.,Vector3(7.,1.9,10.5),j.quay_welcome,"",j.traffic.light_root,"beacon"],
			[j.boat,.8,Vector3(2.4,1.6,-5.8),"船夫：我认得这道光了。以后起雾也能从北岬进港。","回到舵边"]])
		return
	var subject:Node3D=j.guests[0]
	var line:="琴师：借个座儿？我这把琴看着大，抱起来就不占地方了。"
	var answer:="船夫：岸上还有人呢，靠近些，听听谁跟咱们顺路。"
	var key:="ferry"
	var carrying_freight:bool=j.bread_loaded or j.fruit_reserved
	if j.grain_status==1 or (j.lighter and j.worker_signed and j.grain_status==0 and not j.worker_aboard and not carrying_freight and not j.letter_is_current()):
		subject=j.lighter.hull;line="这艘驳船吃水深，满船麦子等着进港。";answer="船夫：过窄口得替船尾也留个弯。";key="grain"
	elif j.worker_aboard:
		subject=j.worker;line="窑工：哎，到蓝棚叫我一声。我一坐下来，眼皮就不听使唤了。";answer="把船靠到蓝棚木阶，让晚班的人上岸。";key="worker"
	elif j.works==3 and not j.worker_signed and not carrying_freight and not j.letter_is_current():
		subject=j.pots.buyer;line="窑工：师傅，等我一下！就差把窑门封上了。末班船可别走哇！";answer="蓝棚的木阶亮着灯。窑工今晚想从那儿上岸。";key="worker"
	elif j.letter_is_current():
		subject=j.letter_writer if j.letter_stage==0 else j.family_letter;line="女孩：爷爷认得爸爸的船号，可他听不出爸爸吃没吃上饭呀。我写给他了。";answer="这封信要上山。双灯窑有人明早顺路。";key="letter"
	elif j.works==2 or (not carrying_freight and (j.works==1 or (j.harbor_bell and j.works==0))):
		subject=j.lantern_crate if j.works==2 else j.pots.potter
		line="窑工：昨晚下船，一脚就踩进水里了。";answer="把船上的陶灯带回木阶吧。" if j.works==2 else "东岸窑口还亮着火，去听听窑工的主意。";key="lantern"
	elif j.bread_loaded or j.fruit_reserved:
		subject=j.fruit_crate if j.fruit_reserved else j.boat;line="双灯窑的炉火还亮着，窑工正等这趟捎货。";answer="把船靠到东岸，让晚班的人接货。";key="night_freight"
	var eye:=Vector3(-3.25,1.6,4.25)
	if key=="letter":eye=eye.rotated(Vector3.UP,PI)*.65
	if key=="lantern" and j.works==0:
		play(j,key,j.cam,[
			[j.quay.stair_worker,.95,Vector3(-1.7,1.5,4.1),"船夫：港钟一响，船能进来了。可你看，他端着饭，连第一级台阶都看不清。"],
			[j.pots.potter,.95,Vector3(-3.25,1.6,4.25),"对岸双灯窑还亮着火。咱们划过去，问窑工借盏灯。","划去双灯窑"]])
	else:
		play(j,key,j.cam,[[subject,1.12 if key=="letter" and j.letter_stage==0 else .65,eye,line],[j.boat,1.,Vector3(3.,2.8,-6.2),answer,"接过船桨",j.boat,"rock"]])
	if is_instance_valid(j.handover_fade):j.handover_fade.hide()
	j.first_look=4.

static func spring_route(g)->void:
	var s=g.spring
	if s.step==4:
		play(g,"orchard",g.cam,[[s.garden_worker,1.15,Vector3(3.6,1.65,4.2),"园工：你尝一个。先前我让这树挂仨果就谢天谢地了，如今一摘就是一筐。"],[g.truck,1.,Vector3(4.,2.7,6.),"客舍近，海港远。你想让哪一边先尝到？","回到车旁"]])
	elif s.step==0:
		play(g,"canal",g.cam,[[s.garden_worker,1.05,Vector3(3.4,1.6,4.2).rotated(Vector3.UP,PI/3),"园工：昨儿我舀了半桶，还嫌水浑。今儿你看看，连桶底都湿不了。"],[s.wheel,1.,Vector3(5.,3.7,-7.),"渠首的水轮停了，中间空着一个轴位。"],[s.loading_part,.35,Vector3(2.7,1.5,3.8).rotated(Vector3.UP,-PI/3),"渠匠：铜轮里住着泉女。我喊她下来，她嫌走路慢。得，劳驾你连轮送去渠首。","去接泉眼"]])

	elif s.step==1:
		play(g,"canal_cargo",g.cam,[[s.cart_part,.8,Vector3(3.1,1.6,-3.2),"泉女：走吧，去渠首。河嘛，打我出生就跟着我，丢不了。","出发"]])
	else:
		var part:Node3D=s.wheel if s.step<3 else s.garden_worker
		var words:=["","泉女：把我安在连拱下的水轮上吧。","轮毂就位了。渠匠在等你试闸。","水已到渠尾。园工正等你开最后一道闸。"]
		play(g,"canal_resume_"+str(s.step),g.cam,[[part,1.,Vector3(4.,2.4,6.),words[s.step]],[g.truck,1.,Vector3(4.,2.,5.),"沿着水渠过去，就能接着干了。","继续这一程"]])
