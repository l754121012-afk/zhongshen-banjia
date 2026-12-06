extends Node3D

const RIVET_BEATS:=[0.,.23,.58]
var actor:Node3D
var voice:=preload("res://speaker_articulation.gd").new()
var rivet:=AudioStreamPlayer3D.new()
var tool:Node3D
var rivet_age:=-1.
var rivet_index:=0
var last_landing:=""
var met:=false
var greeting_this_stop:=false
var spoken_text:=""

func _ready()->void:
	add_child(rivet)
	rivet.stream=preload("res://audio/port_rivet.wav")
	rivet.max_distance=22.;rivet.unit_size=4.5;rivet.volume_db=-7.

func meet(crew)->void:
	actor=crew.person
	crew.head.get_node("Speech").hide();crew.head.get_node("Smile").hide()
	voice.fit(crew.head)
	var art:=preload("res://workshop.gd").new()
	tool=art.group(actor.get_node("ArmR"),Vector3(0,-.42,.06))
	art.beam(tool,Vector3(-.02,.015,.02),Vector3(.02,.07,.41),.026,"#866447")
	art.box(tool,Vector3(.02,.07,.39),Vector3(.22,.095,.084),"#515951");tool.hide()

func repair(game)->void:
	rivet.global_position=game.freight.global_position
	rivet_age=0.;rivet_index=0

func contact(game)->void:
	var rig=game.rig
	var words:String
	if rig.gentle:
		last_landing="soft"
		words="听见没？昨儿他们往这儿扔个空筐，动静都比你大。"
	elif rig.over_truck_bed(game.freight.global_position):
		last_landing="truck"
		words="哎哟，车板！我都替你那根车轴疼。先把钩收回来。"
	elif rig.alignment>1.85:
		last_landing="miss"
		words="当心脚！垫子在那头，这口钟我一个人可扶不住。"
	elif game.hp-game.port_impact_loss()<30.:
		last_landing="crack"
		words="这声儿发哑。别往架上挂！收回来，我看看钟口。"
	else:
		last_landing="edge"
		words="我听见了，磕的是垫边。别急……这不站稳了嘛，能挂。"
	game.tell("铜匠："+words,5.4)

func tick(game,dt:float)->void:
	var stage:String=game.stage
	if not game.port_crane.quay_hand.visible:return
	if not actor:meet(game.port_crane.quay_hand)
	if stage!="dock":greeting_this_stop=false
	if stage=="dock" and not met:
		met=true;greeting_this_stop=true
		game.save()
		var words:="停这儿就好。大老远听见车响，我还以为你们把钟一路敲下来了。"
		if game.hp<30.:words="这条缝可瞒不过我。先别吊，让我拿两根铆钉来。"
		game.tell("铜匠："+words,5.1)
	var knock:=0.
	if rivet_age>=0.:
		rivet_age+=dt
		if rivet_index<RIVET_BEATS.size() and rivet_age>=RIVET_BEATS[rivet_index]:
			rivet.pitch_scale=[1.12,.98,.84][rivet_index]
			rivet.play()
			rivet_index+=1
		if rivet_index>0:knock=1.-smoothstep(.04,.19,rivet_age-float(RIVET_BEATS[rivet_index-1]))
		if rivet_age>.92:rivet_age=-1.
	var speaking:bool=game.phrase_left>0. and game.phrase.begins_with("铜匠：")
	var line:String=game.phrase if speaking else ""
	if line!=spoken_text:
		spoken_text=line;voice.read(line.trim_prefix("铜匠："))
	voice.animate(dt,game.elapsed,.27,speaking,.42)
	tool.visible=rivet_age>=0. and stage=="dock"
	if tool.visible:actor.get_node("ArmR").rotation.x=-.48-.84*knock