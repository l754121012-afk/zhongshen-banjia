extends Node3D

var wick:=StandardMaterial3D.new()
var lamp:=OmniLight3D.new()
var leaves:Array[Node3D]=[]
var opening:=0.
var strength:=-2.

func build(flame:MeshInstance3D)->void:
	var art:=preload("res://workshop.gd").new()
	flame.get_parent().add_child(self)
	position=Vector3.UP*6.99
	wick.albedo_color=Color("#a17b4f");wick.emission_enabled=true
	wick.emission=Color("#ffc77e");wick.emission_energy_multiplier=.12
	flame.material_override=wick
	add_child(lamp);lamp.light_color=Color("#ffc479")
	lamp.omni_range=4.8;lamp.light_specular=.16;lamp.hide()
	for side:float in [-1.,1.]:
		var pivot:=art.group(self,Vector3(-.59,0,side*.64))
		var board:=art.box(pivot,Vector3(0,-.09,-side*.25),Vector3(.065,1.00,.48),"#526a61")
		for y:float in [-.45,.22]:
			art.box(pivot,Vector3(-.042,y,-side*.25),Vector3(.058,.070,.47),"#887856")
		leaves.append(pivot)

# In port the idle shutters shade the oil. Once the hanging bell speaks,
# they open towards the ship and the beacon stays lit through the receipt.
func show_reply(stage:String,age:float)->void:
	var next:=0.
	if stage=="arrival":next=smoothstep(.40,1.40,age)
	elif stage in ["ledger","invite"]:next=1.
	var flash:=exp(-2.8*absf(age-2.75))*.32 if stage=="arrival" else 0.
	var power:=next+flash
	if absf(strength-power)<.001 and absf(opening-next)<.001:return
	strength=power;opening=next
	leaves[0].rotation.y=-lerpf(.02,1.28,next)
	leaves[1].rotation.y=lerpf(.02,1.28,next)
	wick.emission_energy_multiplier=.12+3.45*power
	lamp.visible=power>.05
	lamp.light_energy=1.85*power
