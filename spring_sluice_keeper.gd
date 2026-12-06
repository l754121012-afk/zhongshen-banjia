extends RefCounted

const Art=preload("res://workshop.gd")
const Attire=preload("res://trade_attire.gd")
const Face=preload("res://zephyr_counter_faces.gd")
const Hand=preload("res://inn_serving_hand.gd")
var face:=Face.new()
var arms:Array[RefCounted]=[]
var a:=Art.new()
var target:=Vector3.ZERO
var previous_opening:=-1.
var previous_clock:=-1.
var gaze_hold:=0.
var effort:=0.


func fabric(color:String,pattern:String)->ShaderMaterial:
	var cloth:=ShaderMaterial.new()
	cloth.shader=preload("res://inn_potter_linen.gdshader")
	cloth.set_shader_parameter("linen",preload("res://art/kiln_linen.png"))
	cloth.set_shader_parameter("dye",Color(color))
	cloth.set_shader_parameter(pattern,true)
	return cloth

func outfit(actor:Node3D)->void:
	for key in ["head_E7D8B9","head_E4A647","head_BC5849","head_B95747","body_A76C47","body_C29564","body_E7D8B9"]:
		var old:=actor.find_child(key,true,false) as MeshInstance3D
		if old:old.hide()
	var jacket:=actor.find_child("body_267A73",true,false) as MeshInstance3D
	jacket.material_override=fabric("#435e68","woven_band")
	var waist:=actor.find_child("body_B95747",true,false) as MeshInstance3D
	if waist:waist.material_override=preload("res://work_cloth.gd").linen("#835c47")
	face.fit(actor,"neighbour")
	face.head.scale*=1.18
	var skin:=face.head.get_node("head_E5AD80") as MeshInstance3D
	(skin.material_override as ShaderMaterial).set_shader_parameter("pigment",Color("#bd9881"))
	(skin.material_override as ShaderMaterial).set_shader_parameter("profile",.24)
	var kerchief:=a.group(actor,Vector3(0,1.77,-.017))
	var folded:=MeshInstance3D.new()
	folded.mesh=preload("res://art/workers/sewn_headcloth.res")
	var twill:=ShaderMaterial.new()
	twill.shader=preload("res://inn_kerchief.gdshader")
	twill.set_shader_parameter("flax",preload("res://art/kiln_linen.png"))
	twill.set_shader_parameter("dye_dark",Vector3(.112,.034,.030))
	twill.set_shader_parameter("dye_light",Vector3(.294,.093,.062))
	folded.material_override=twill
	kerchief.add_child(folded)
	folded.rotation.z=-.15
	var knot:=a.ball(kerchief,Vector3(-.31,.02,.11),Vector3(.18,.12,.17),"#9f5739")
	knot.material_override=folded.material_override
	for i in 2:
		var end:=a.ball(kerchief,Vector3(-.32-i*.066,-.077,.09-i*.038),Vector3(.10,.24,.055),"#965237")
		end.rotation.z=.19+i*.36;end.material_override=folded.material_override
	var apron:=MeshInstance3D.new()
	apron.mesh=Attire.apron_pattern("miller")
	apron.material_override=fabric("#647479","apron")
	actor.add_child(apron)
	var clasp:=a.group(actor,Vector3(-.16,1.113,.228))
	var keeper:=a.ring(clasp,Vector3.ZERO,.052,.010,"#bb9862")
	keeper.rotation.x=PI*.5
	a.beam(clasp,Vector3(0,-.027,0),Vector3(-.039,-.17,.012),.013,"#af8855")
	var float_light:=OmniLight3D.new()
	actor.add_child(float_light)
	float_light.position=Vector3(.34,2.03,.85)
	float_light.light_color=Color("#dfd7bf")
	float_light.light_energy=.47
	float_light.omni_range=1.9
	float_light.omni_attenuation=1.6
	for side:float in [-1.,1.]:
		actor.get_node("ArmL" if side<0 else "ArmR").hide()
		var arm:=Hand.new()
		arm.fit(actor,side)
		var sleeve:=arm.upper.get_child(0) as MeshInstance3D
		sleeve.material_override=jacket.material_override
		var cuff:=arm.upper.get_child(1) as MeshInstance3D
		cuff.material_override=fabric("#a69063","woven_band")
		sleeve.scale=Vector3(.215,1.08,.225)
		cuff.scale=Vector3(.80,.86,.82)
		var fore:=arm.fore.get_child(0) as MeshInstance3D
		fore.scale=Vector3(.132,1.04,.126)
		arm.palm.scale=Vector3(.91,.89,.93)
		arms.append(arm)

func work(actor:Node3D,grips:Array[Node3D],wheel_socket:Node3D,float_marker:Node3D,cargo:Node3D,opening:float,step:int,testing:bool,transfer:float,arrival:float,t:float)->void:
	var dt:=clampf(t-previous_clock,0.,.12) if previous_clock>=0. and t>=previous_clock else .1
	var velocity:float=(opening-previous_opening)/maxf(.001,dt) if previous_opening>=0. else 0.
	if testing and absf(velocity)>.08:gaze_hold=.26
	gaze_hold=maxf(0.,gaze_hold-dt)
	effort=lerpf(effort,clampf(velocity,-1.,1.) if testing else 0.,1.-exp(-dt*12.))
	previous_opening=opening
	previous_clock=t
	var strong_hold:=float(float_marker.get_meta(&"steady_fraction",0.)) if float_marker and testing else 0.
	var ease:=smoothstep(.43,.96,strong_hold)
	var release:=smoothstep(.0,1.26,arrival) if step>=3 else 0.
	var unload:=maxf(.47*ease,release)
	actor.rotation.y=-2.97+.18*release
	actor.rotation.x=lerpf(.14+.16*effort,-.065,unload)
	actor.rotation.z=-.095*effort+.048*unload
	actor.position=Vector3(-1.76-.075*effort-.04*unload,.416-.028*absf(effort),-1.75+.07*release)
	var focus:=grips[1].global_position
	if step==1:focus=cargo.global_position+Vector3.UP*.7
	elif transfer>0.:focus=wheel_socket.global_position
	elif testing and float_marker:
		focus=float_marker.global_position
		# The worker glances down at the handle at the onset of a stroke,
		# then checks the gauge while holding its position.
		focus=focus.lerp(grips[1].global_position,.35*smoothstep(.02,.26,gaze_hold))
	elif step>=3:
		focus=wheel_socket.global_position+Vector3.UP*.65
	if target==Vector3.ZERO:target=focus
	target=target.lerp(focus,1.-exp(-dt*6.))
	face.watch(actor,target,t,release*.61)
	face.head.rotation.y=clampf(face.head.rotation.y,-.50,.56)
	for i in 2:
		var side:=float(i*2-1)
		var hand_release:=smoothstep(.16+i*.34,.95+i*.34,arrival) if step>=3 else 0.
		var point:=actor.to_local(grips[1-i].global_position)+Vector3(0,.048,-.015)
		point=point.lerp(Vector3(side*.32,.76,.18),hand_release)
		var squeeze:=1.-smoothstep(.0,.50,hand_release)
		if step==1 and i==0:
			point=actor.to_local(wheel_socket.global_position)-Vector3(side*.38,1.18,0)
			point=Vector3(side*.38,1.18,0)+point.normalized()*.61
			squeeze=0.
		arms[i].shoulder=Vector3(side*.35,1.18-.058*unload-.028*hand_release,0)
		arms[i].reach(point,squeeze,.11+.13*effort,lerpf(1.78,.62,hand_release))
