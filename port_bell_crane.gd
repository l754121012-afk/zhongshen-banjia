extends "res://quay_crane.gd"

var recovery_from:Vector3
var recovery_roll:float
var recovery_time:=0.
var contact_point:Vector3
var mount_weight:=0.
var lifting_hook:Node3D
var release_point:Vector3
var released_at:=0.
var landing_sight:Node3D
var contact_voice:=AudioStreamPlayer3D.new()
var impact_roll:=0.
var bogie_wheels:Array[Node3D]=[]
var line_drum:Node3D
var wind_cloth:ShaderMaterial

func build_station(game,loading_point:Vector3,destination:Vector2,pad_elevation:float=-INF)->void:
	super.build_station(game,loading_point,destination,pad_elevation)
	add_child(contact_voice)
	contact_voice.unit_size=10.
	build_carriage()
	var canvas:=ShaderMaterial.new()
	canvas.shader=preload("res://port_landing_canvas.gdshader")
	(cushion.get_child(0) as MeshInstance3D).material_override=canvas
	art.ring(cushion,Vector3.UP*.068,CORE-.048,.049,"#4f8475")
	landing_sight=art.group(self)
	var outline:=art.ring(landing_sight,Vector3.ZERO,.17,.023,"#e8d6a3")
	var chalk:=art.material("#e8d6a3").duplicate() as StandardMaterial3D
	chalk.emission_enabled=true
	chalk.emission=Color("#f1d9a1")
	chalk.emission_energy_multiplier=.42
	outline.material_override=chalk
	var shade:=art.material("#293c3c").duplicate() as StandardMaterial3D
	shade.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	shade.albedo_color=Color("#293c3c92")
	shadow.material_override=shade
	lifting_hook=art.group(self)
	art.beam(lifting_hook,Vector3(0,.20,0),Vector3(-.06,.075,0),.042,"#6a6758")
	art.beam(lifting_hook,Vector3(-.06,.075,0),Vector3(.005,0,0),.042,"#6a6758")
	art.beam(lifting_hook,Vector3(.005,0,0),Vector3(.09,.052,0),.036,"#b79b64")
	park(false)
	# Stitch and edge binding follow the same squash as the bag.
	art.ring(cushion,Vector3.UP*.064,CORE-.016,.018,"#41695f")
	art.ring(cushion,Vector3.UP*.045,CORE-.008,.014,"#314f49")
	for index in 12:
		var a:=TAU*index/12.
		var lug:=art.box(self,pad+Vector3(cos(a)*1.10,.024,sin(a)*1.10),Vector3(.052,.021,.078),"#aa7546")
		lug.rotation.y=-a

func build_carriage()->void:
	(slider.get_child(0) as Node3D).hide()
	(streamer.get_child(0) as Node3D).hide()
	var carriage:=art.group(slider)
	carriage.rotation.y=atan2(-axis.z,axis.x)
	for side in [-1.,1.]:
		art.box(carriage,Vector3(0,.06,side*.22),Vector3(.86,.18,.075),"#605546")
		for end in [-1.,1.]:
			var wheel:=art.group(carriage,Vector3(end*.30,.15,side*.16))
			bogie_wheels.append(wheel)
			art.cyl(wheel,Vector3.ZERO,.169,.169,.11,"#575751",16).rotation.x=PI*.5
			art.cyl(wheel,Vector3(0,0,side*.058),.183,.183,.035,"#ac8956",16).rotation.x=PI*.5
			art.box(wheel,Vector3(0,0,side*.082),Vector3(.20,.038,.025),"#5d5a48")
		art.beam(carriage,Vector3(-.34,.05,side*.22),Vector3(0,-.24,side*.22),.042,"#806546")
		art.beam(carriage,Vector3(.34,.05,side*.22),Vector3(0,-.24,side*.22),.042,"#806546")
	line_drum=art.group(carriage,Vector3.DOWN*.23)
	art.cyl(line_drum,Vector3.ZERO,.13,.13,.40,"#9c7c4c",14).rotation.x=PI*.5
	for j in 6:
		var coil:=art.ring(line_drum,Vector3(0,0,(j-2.5)*.055),.137,.024,"#bfa173")
		coil.rotation.x=PI*.5
	art.beam(slider,Vector3.UP*.22,Vector3.UP*.83,.027,"#806643")
	streamer.position.y=.79
	var ribbon:=ImmediateMesh.new()
	ribbon.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for j in 9:
		var u:=j/8.
		for side in [0.,1.]:
			ribbon.surface_set_uv(Vector2(u,side))
			ribbon.surface_set_normal(Vector3.FORWARD)
			ribbon.surface_add_vertex(Vector3(1.02*u,(side-.5)*lerpf(.23,.09,u),0))
	ribbon.surface_end()
	wind_cloth=ShaderMaterial.new()
	wind_cloth.shader=preload("res://port_wind_ribbon.gdshader")
	var pennant:=MeshInstance3D.new()
	pennant.mesh=ribbon;pennant.material_override=wind_cloth
	pennant.extra_cull_margin=.85
	streamer.add_child(pennant)

func draw_hook(point:Vector3)->void:
	lifting_hook.global_position=point
	var top:=line_drum.global_position
	line_drum.rotation.z=point.y/.137
	var foot:=point+Vector3.UP*.2
	rope.global_position=(top+foot)*.5
	rope.scale.y=top.distance_to(foot)
	rope.quaternion=Quaternion(Vector3.UP,(top-foot).normalized())
	rope.show()

func parked_tip()->Vector3:
	return slider.global_position-Vector3.UP*.63

func park(delivered:bool)->void:
	phase="idle"
	trolley=length if delivered else 0.
	slider.position=Vector3(start.x,pad.y+5.7,start.z)+axis*trolley
	draw_hook(parked_tip())
	shadow.hide()
	landing_sight.hide()

func take_load()->void:
	bay.freight.reparent(bay,true)
	for mote in cushion_dust:mote.queue_free()
	cushion_dust.clear()
	if is_instance_valid(contact_ring):contact_ring.queue_free()
	cushion.scale=Vector3.ONE
	shadow.show()
	time=0.;contact_time=0.;recovery_time=0.;mount_weight=0.
	velocity=0.;swing=0.;swing_v=0.;gust_left=0.
	damage=0.;gentle=false;hint="吊索起货"
	schedule_gust()
	phase="lift"

func release()->void:
	if phase!="carry":return
	release_point=lifting_hook.global_position
	released_at=time
	super.release()
	landing_sight.hide()
	draw_hook(release_point)

func update_geometry(p:Vector3)->void:
	super.update_geometry(p)
	if not lifting_hook:return
	var below:=landing_floor(p)
	shadow.position=Vector3(p.x,marker_height(p,below)+.020,p.z)
	var spread:=1.+.14*clampf((p.y-below)/height,0.,1.)
	shadow.scale=Vector3(spread,1.,spread)
	var crown:Vector3=bay.freight.to_global(Vector3.UP*1.43)
	if phase=="fall":
		draw_hook(release_point.lerp(parked_tip(),smoothstep(.04,.54,time-released_at)))
	elif phase=="recover":
		draw_hook(parked_tip().lerp(crown,smoothstep(0.,.30,recovery_time)))
	else:
		draw_hook(crown)

func tick(dt:float,steer:float)->bool:
	if phase=="lift":
		time+=dt
		var rise:=smoothstep(.24,.72,time)
		update_geometry(start.lerp(Vector3(start.x,pad.y+height,start.z),rise))
		var crown:Vector3=bay.freight.to_global(Vector3.UP*1.43)
		draw_hook(parked_tip().lerp(crown,smoothstep(0.,.23,time)))
		if time>=.72:phase="carry"
		return false
	var previous_phase:=phase
	var ready:=super.tick(dt,steer)
	if phase=="carry":
		for wheel in bogie_wheels:wheel.rotation.z=-trolley/.169
		var warning:=1.-smoothstep(0.,.65,gust_wait)
		var gust:=sin(PI*clampf(gust_left/gust_duration,0.,1.))
		streamer.rotation.z=0.
		wind_cloth.set_shader_parameter("tension",.12+.43*warning+.45*gust)
		wind_cloth.set_shader_parameter("phase",time)
		var projected:=project_contact(bay.freight.global_position,dt)
		landing_sight.position=Vector3(projected.x,marker_height(projected,projected.y)+.056,projected.z)
		landing_sight.show()
	if phase=="landed":
		if previous_phase=="fall":impact_roll=bay.freight.rotation.z
		if not gentle:
			var lean:=clampf((bay.freight.global_position-pad).dot(axis),-1.,1.)
			bay.freight.rotation.z=impact_roll+.095*lean*sin(contact_time*24.)*exp(-contact_time*9.)
		draw_hook(release_point.lerp(parked_tip(),smoothstep(.04,.54,time-released_at)))
	return ready

func marker_height(point:Vector3,contact_y:float)->float:
	var radius:=Vector2(point.x-pad.x,point.z-pad.z).length()
	if radius<=CORE:return maxf(contact_y,pad.y+.136)
	if radius<=1.22:return maxf(contact_y,pad.y+.045)
	return contact_y

func project_contact(point:Vector3,dt:float)->Vector3:
	var step:=clampf(dt,1./240.,1./24.)
	var drift:=axis*(velocity+swing_v)
	for i in ceili(2./step):
		drift.y-=GRAVITY*step
		point+=drift*step
		var floor_y:=landing_floor(point)
		if point.y<=floor_y:
			point.y=floor_y
			break
	return point

func over_truck_bed(p:Vector3)->bool:
	return absf(p.x-start.x)<=1.25 and absf(p.z-start.z)<=1.18

func surface_height(p:Vector3,original:float)->float:
	return maxf(start.y,original) if over_truck_bed(p) else original

func set_cushion_contact(u:float)->void:
	if mount_weight==0.:contact_point=bay.freight.global_position
	# A small rebound leaves the pad loaded until the block takes the weight.
	mount_weight=.46*smoothstep(0.,.12,u)+.42*sin(TAU*u)*exp(-2.7*u)
	cushion.scale=Vector3(1.+.20*mount_weight,1.-mount_weight,1.+.20*mount_weight)
	bay.freight.global_position=contact_point+Vector3.UP*(.042-.075*mount_weight)

func unload_cushion(lift_height:float)->void:
	if gentle:cushion.scale=Vector3(1.092,.54,1.092).lerp(Vector3.ONE,smoothstep(0.,.12,lift_height))

func begin_recovery()->void:
	phase="recover"
	recovery_from=bay.freight.global_position
	recovery_roll=bay.freight.rotation.z
	contact_ring.hide()
	rope.show()

func recover(dt:float)->bool:
	recovery_time+=dt
	var clearance:=pad.y+height
	var lift:=smoothstep(.32,.97,recovery_time)
	var across:=smoothstep(.91,2.05,recovery_time)
	var lower:=smoothstep(2.,2.62,recovery_time)
	var p:=recovery_from.lerp(start,across)
	p.y=lerpf(lerpf(recovery_from.y,clearance,lift),start.y,lower)
	trolley=(p-start).dot(axis)
	bay.freight.rotation.z=recovery_roll*(1.-lift)
	update_geometry(p)
	return recovery_time>=2.67

func play_contact()->void:
	contact_voice.global_position=bay.freight.global_position
	contact_voice.stream=preload("res://audio/port_felt_thud.wav") if gentle else preload("res://audio/port_bronze_knock.wav")
	contact_voice.volume_db=-2.5 if gentle else -3.5
	contact_voice.play()
