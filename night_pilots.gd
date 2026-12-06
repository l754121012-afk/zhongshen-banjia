extends Node3D

const POINTS := [Vector2(19.1,15.6),Vector2(10.3,15.8),Vector2(2.3,18.1),Vector2(-5.7,20.7)]
var craft:=preload("res://workshop.gd").new()
var lamps:Array[Node3D]=[]
var lenses:Array[StandardMaterial3D]=[]
var brightness:=PackedFloat32Array([0.,0.,0.,0.])
var previous_light:=PackedFloat32Array([0.,0.,0.,0.])
var circles:Array[MeshInstance3D]=[]
var echo_colors:Array[StandardMaterial3D]=[]
var brass_fins:Array[Node3D]=[]
var bell_delay:=0.38
var wave:=-1.
var starts:Array[float]=[]
var answered:=false
var reply:=AudioStreamPlayer3D.new()
var reflector:Node3D
const PilotHead:=preload("res://sail_pilot_head.gd")
var heads:Array[Node3D]=[]
var shutter_sounds:Array[AudioStreamPlayer3D]=[]
var home_port:=Vector2.ZERO
var base_fog:=0.
var clock:=0.
var near_reef_colors:=false

func build(quay:Node3D,environment:Environment)->void:
	base_fog=environment.fog_density
	home_port=Vector2(quay.position.x,quay.position.z)-Vector2(0,3.4)
	var waterlight:=PilotHead.waterlight_shader()
	for i in POINTS.size():
		var pt:Vector2=POINTS[i]
		var n:=craft.group(self,Vector3(pt.x,.04,pt.y+1.7));lamps.append(n)
		craft.cyl(n,Vector3.UP*.12,.49,.36,.28,"#355658",14)
		craft.ring(n,Vector3.UP*.24,.44,.046,"#cb9b5e")
		for side in [-1,1]:
			craft.beam(n,Vector3(side*.36,.25,0),Vector3(side*.13,1.02,0),.034,"#b68d58")
		var pennant:=craft.group(n,Vector3(0,1.55,0));brass_fins.append(pennant)
		craft.beam(pennant,Vector3.ZERO,Vector3.UP*.48,.025,"#ad8c59")
		var blade:=craft.ball(pennant,Vector3(.14,.30,0),Vector3(.33,.15,.039),"#68aaa3")
		blade.rotation.z=.21
		craft.beam(n,Vector3.UP*.30,Vector3.UP*1.20,.042,"#9f815e")
		craft.cyl(n,Vector3.UP*1.04,.21,.22,.09,"#a08758",12)
		var glass:=craft.ball(n,Vector3.UP*1.23,Vector3(.32,.37,.32),"#ffd28a")
		var material:=StandardMaterial3D.new();glass.material_override=material
		material.emission_enabled=true;material.emission=Color("#ffc478");lenses.append(material)
		craft.cyl(n,Vector3.UP*1.46,.05,.26,.15,"#446869",12)
		var water_ring:=craft.ring(self,Vector3(pt.x,-.41,pt.y+1.7),.8,.025,"#f6c782")
		var ink:=StandardMaterial3D.new();ink.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED;ink.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		water_ring.material_override=ink;water_ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		circles.append(water_ring);echo_colors.append(ink)
		var target:Vector2=POINTS[i+1]+Vector2(0,3.) if i+1<POINTS.size() else home_port
		var head:=PilotHead.new();add_child(head);heads.append(head)
		head.position=n.position
		head.build(n,target-Vector2(n.position.x,n.position.z),waterlight)
		var sound:=AudioStreamPlayer3D.new()
		n.add_child(sound)
		sound.position.y=1.24
		sound.stream=preload("res://audio/pilot_shutters.wav")
		sound.pitch_scale=1.06-i*.034
		sound.volume_db=-9.
		sound.unit_size=11.
		sound.max_distance=32.
		shutter_sounds.append(sound)
	add_child(reply);reply.position=quay.position+Vector3.UP*2.
	reply.stream=preload("res://audio/bronze_reply.wav");reply.unit_size=18.;reply.max_distance=95.

func call_from(p:Vector2)->void:
	previous_light=brightness.duplicate()
	wave=0.;answered=false;starts.clear()
	bell_delay=clampf(p.distance_to(POINTS[-1])/34.,.32,.92)
	for point:Vector2 in POINTS:starts.append(bell_delay+.12+point.distance_to(POINTS[-1])/18.)

func tick(dt:float,p:Vector2,works:int,environment:Environment)->void:
	clock+=dt
	var corridor:=1.-smoothstep(6.,16.,absf(p.y-16.))
	environment.fog_enabled=true;environment.fog_density=base_fog+corridor*.0026
	if wave>=0.:
		wave+=dt
		if wave>bell_delay and not answered:answered=true;reply.play()
		if wave>9.:wave=-1.
	for i in lamps.size():
		var light:=0.
		if wave>=0.:light=smoothstep(starts[i],starts[i]+.22,wave)*(1.-smoothstep(5.8,8.8,wave))
		var crest_age:float=wave-starts[0]-.25-i*.48 if wave>=0. else -1.
		var pass_age:=fposmod(crest_age,2.95)
		var crest:=0.0
		if works==2 and wave>=0.:
			# One mechanical catch on the first return sweep, from the lantern itself.
			if crest_age>=0. and crest_age<dt:shutter_sounds[i].play()
			if crest_age>=0.:crest=smoothstep(0.,.14,pass_age)*(1.-smoothstep(.28,.74,pass_age))
			# Once the last shutter is open, the reflected sweep runs back towards the quay.
			light*=lerpf(1.,.58+.42*crest,smoothstep(starts[0],starts[0]+.23,wave))
		if wave>=0.:light=maxf(light,previous_light[i]*(1.-smoothstep(0.,.92,wave)))
		if works==3:light=maxf(light,.52)
		lenses[i].albedo_color=Color("#716957").lerp(Color("#ffe4a3"),light)
		lenses[i].emission_energy_multiplier=2.6*light
		lamps[i].rotation.z=.05*sin(clock*1.5+i)
		var elapsed:=wave-starts[i] if wave>=0. else -1.
		circles[i].visible=elapsed>=0. and elapsed<1.46
		if circles[i].visible:
			var u:=elapsed/1.46
			circles[i].scale=Vector3.ONE*(.4+3.0*u)
			echo_colors[i].albedo_color=Color(.96,.81,.55,(1.-u)*.84)
		brass_fins[i].rotation.y=.32*sin(clock*1.42+i)
		brightness[i]=light
		heads[i].show_signal(light,elapsed,clampf(pass_age/.74,0.,1.),works==2 and wave>=0.)

func swing_bell(bell:Node3D,dt:float)->void:
	if not is_instance_valid(bell):return
	var t:=wave-bell_delay
	var ring:=exp(-t*1.65) if t>=0. else 0.
	bell.body.rotation.z=.164*sin(t*10.5)*ring
	bell.tongue.rotation.z=-.33*sin(t*10.5-.29)*ring
	bell.answer(ring,dt)

func reflect_lights(water:ShaderMaterial)->void:
	water.set_shader_parameter("mirror_on",is_instance_valid(reflector))
	if is_instance_valid(reflector):reflector.illuminate(water)
	for i in POINTS.size():
		var pt:Vector2=POINTS[i]+Vector2(0,1.7)
		water.set_shader_parameter("pilot_"+str(i),Vector3(pt.x,pt.y,brightness[i]))

func tint_reef_edges(reefs:Array[Vector3],rings:Array[Node3D],p:Vector2,carrying_lamp:bool)->void:
	if not carrying_lamp and not near_reef_colors:return
	near_reef_colors=carrying_lamp
	for i in reefs.size():
		var r:=reefs[i]
		var clearance:=p.distance_to(Vector2(r.x,r.z))-r.y
		var danger:=1.-smoothstep(2.5,7.5,clearance) if carrying_lamp else 1.
		var color:=Color("#8e7881").lerp(Color("#ffc1a5"),danger)
		var mat:StandardMaterial3D=rings[i].material_override
		mat.albedo_color=Color(color,lerpf(.22,.55,danger))
		mat.emission=color
		mat.emission_energy_multiplier=lerpf(.16,1.25,danger)


func mount_mirror(quay:Node3D,rock:Vector3)->void:
	if is_instance_valid(reflector):return
	var mount:=craft.group(quay,Vector3(3.36,.20,-1.19))
	craft.cyl(mount,Vector3.UP*.12,.30,.35,.24,"#526d69",16)
	craft.beam(mount,Vector3.UP*.20,Vector3.UP*1.42,.065,"#b29463")
	reflector=preload("res://quay_mirror.gd").new()
	mount.add_child(reflector)
	reflector.position=Vector3.UP*1.40
	reflector.build(Vector3(rock.x,-.45,rock.z),rock.y+.63)
