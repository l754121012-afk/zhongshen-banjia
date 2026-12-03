extends "res://quay_crane.gd"

const SEAT_RADIUS:=1.22
var rail_y:float
var catch_start:Vector3
var catch_roll:Vector3
var catch_time:=0.
var tail:MeshInstance3D
var slack:MeshInstance3D
var hook:MeshInstance3D
var release_age:=0.
var released_lug:Vector3
var sheave:Node3D
var axle_sound:=AudioStreamPlayer.new()
var rolling:=false
var sight:Node3D
var seat_glaze:StandardMaterial3D
var tray:Node3D

func build_station(game,loading_point:Vector3,destination:Vector2,pad_elevation:float=-INF)->void:
	bay=game
	start=loading_point
	pad=Vector3(destination.x,pad_elevation,destination.y)
	raised_pad=true
	var span:=Vector3(pad.x-start.x,0,pad.z-start.z)
	length=span.length()
	axis=span.normalized() if length>.01 else Vector3.RIGHT
	rail_y=pad.y+5.7
	var side:=axis.cross(Vector3.UP)
	var rail:=Vector3(pad.x,rail_y,pad.z)
	var mast:=rail+axis*1.56+side*.84
	var foot:=Vector3(mast.x,.43,mast.z)
	art.beam(self,foot,mast,.14,"#78604c")
	art.beam(self,foot+side*.57,mast-Vector3.UP*2.,.085,"#a17e58")
	art.beam(self,mast,rail+axis*1.56,.13,Art.WOOD)
	art.beam(self,mast-Vector3.UP*1.85,rail-axis*1.4,.09,"#a17e58")
	art.beam(self,rail+axis*1.8,rail-axis*(length+1.95),.11,Art.WOOD)
	for y in [.28,.48,2.65]:art.cyl(self,foot+Vector3.UP*y,.165,.165,.08,"#52766d",12)
	slider=art.group(self)
	art.box(slider,Vector3.ZERO,Vector3(.45,.30,.39),"#9b8161")
	var axle:=art.group(slider,Vector3.DOWN*.08)
	axle.basis=Basis.looking_at(-axis.cross(Vector3.UP),Vector3.UP)
	sheave=art.group(axle)
	var wheel:=art.cyl(sheave,Vector3.ZERO,.21,.21,.16,"#9b7650",20)
	wheel.rotation.x=PI*.5
	for face_z in [-.086,.086]:
		art.box(sheave,Vector3(0,0,face_z),Vector3(.34,.046,.022),"#e1bd7a")
		art.box(sheave,Vector3(0,0,face_z),Vector3(.046,.34,.022),"#e1bd7a")
	add_child(axle_sound)
	axle_sound.stream=preload("res://audio/hemp_winch.wav")
	axle_sound.volume_db=-3.
	streamer=art.group(slider,Vector3.UP*.4)
	art.box(streamer,Vector3(.34,0,0),Vector3(.68,.12,.045),Art.RED)
	rope=art.cyl(self,Vector3.ZERO,.031,.031,1.,"#bb9c6d",8)
	tail=art.cyl(self,Vector3.ZERO,.018,.018,1.,"#8f866b",8)
	slack=art.cyl(self,Vector3.ZERO,.018,.018,1.,"#8f866b",8)
	hook=art.ring(self,Vector3.ZERO,.082,.025,"#c8a371")
	hook.rotation.x=PI*.5
	tray=art.group(self,pad)
	# A cradle under the post catches an eccentric landing and guides it onto the seat.
	for direction in [Vector3.RIGHT,Vector3.BACK]:
		art.beam(tray,-direction*1.17-Vector3.UP*.13,direction*1.17-Vector3.UP*.13,.061,"#866449")
	art.ring(tray,Vector3.DOWN*.10,SEAT_RADIUS,.048,"#b39464")
	var collar:=art.ring(tray,Vector3.UP*.015,.41,.050,"#69a99a")
	seat_glaze=art.material("#69a99a").duplicate() as StandardMaterial3D
	seat_glaze.emission_enabled=true
	seat_glaze.emission=Color("#75b7a3")
	collar.material_override=seat_glaze
	for i in 8:
		var rad:=Vector3(cos(i*PI/4.),0,sin(i*PI/4.))
		art.beam(tray,rad*.40-Vector3.UP*.05,rad*1.2-Vector3.UP*.10,.035,"#a18059")
		if i%2==0:
			art.beam(tray,rad*1.14-Vector3.UP*.10,rad*1.21+Vector3.UP*.09,.055,"#bda270")
	sight=art.group(self)
	var loop:=art.ring(sight,Vector3.ZERO,.205,.042,"#a5ded1")
	var paint:=art.material("#a5ded1").duplicate() as StandardMaterial3D
	paint.emission_enabled=true
	paint.emission=Color("#a5ded1");paint.emission_energy_multiplier=.52
	loop.material_override=paint
	art.cyl(sight,Vector3.UP*.012,.055,.055,.025,Art.CREAM)
	shadow=art.cyl(self,pad,.28,.30,.016,"#354d4d",24)
	cushion=art.group(tray)
	schedule_gust()

func line_between(line:MeshInstance3D,a:Vector3,b:Vector3)->void:
	var v:=b-a
	line.position=(a+b)*.5
	line.scale.y=maxf(.002,v.length())
	if v.length_squared()>.00001:line.quaternion=Quaternion(Vector3.UP,v.normalized())

func update_geometry(point:Vector3)->void:
	bay.freight.global_position=point
	slider.position=Vector3(start.x,rail_y,start.z)+axis*trolley
	var lug:Vector3=bay.freight.to_global(Vector3.UP*1.42)
	var hooked:=phase in ["lift","carry"]
	hook.position=lug if hooked else released_lug.lerp(slider.position+Vector3.DOWN*.55,smoothstep(0.,.38,release_age))
	line_between(rope,slider.position,hook.position)
	rope.show()
	var side:=axis.cross(Vector3.UP)*.19
	var end:=lug+side*.55
	var bend:Vector3=(slider.position+side).lerp(end,.70)
	if phase!="recover":bend+=side*(1.7 if hooked else .7)+Vector3.DOWN*.18
	line_between(tail,slider.position+side,bend)
	line_between(slack,bend,end)
	sheave.rotation.z=-trolley/.21
	shadow.position=Vector3(point.x,receiver_height(point)+.022,point.z)

func receiver_height(point:Vector3)->float:
	if Vector2(point.x-pad.x,point.z-pad.z).length()<=SEAT_RADIUS:return pad.y
	return start.y if Vector2(point.x-start.x,point.z-start.z).length()<.73 else .32

func release()->void:
	if phase!="carry":return
	released_lug=hook.position;release_age=0.;axle_sound.stop()
	super.release()
	sight.hide()
	hint="灯已脱钩"

func tick(dt:float,steer:float)->bool:
	if phase in ["fall","recover","seated"]:release_age+=dt
	if phase=="recover":
		catch_time+=dt
		var across:=smoothstep(.32,1.12,catch_time)
		var p:=catch_start.lerp(start,across)
		p.y=lerpf(catch_start.y,maxf(start.y,catch_start.y)+.74,smoothstep(0.,.39,catch_time))
		p.y=lerpf(p.y,start.y,smoothstep(1.02,1.50,catch_time))
		trolley=(p-start).dot(axis)
		bay.freight.rotation=catch_roll*(1.-across)
		update_geometry(p)
		return catch_time>=1.51
	if phase=="fall":
		fall_velocity.y-=9.8*dt
		var p:Vector3=bay.freight.global_position+fall_velocity*dt
		var floor_y:=receiver_height(p)
		if p.y<=floor_y:
			p.y=floor_y
			alignment=Vector2(p.x-pad.x,p.z-pad.z).length()
			update_geometry(p)
			if alignment>SEAT_RADIUS:
				phase="recover";catch_start=p;catch_roll=bay.freight.rotation;catch_time=0.
				hint="护索接住了灯，正在收回船上"
				bay.ropes.play()
			else:
				phase="seated";gentle=alignment<=CORE
				hint="陶灯落座" if gentle else "托架接住了陶灯"
				bay.sound.play_cue("load")
			shadow.hide()
		else:update_geometry(p)
		return false
	if phase=="seated":
		contact_time+=dt
		return contact_time>=.44
	var done:=super.tick(dt,steer)
	if phase=="carry":
		var p:Vector3=bay.freight.global_position
		if not rolling and absf(velocity)>1.0:
			rolling=true
			axle_sound.play()
		elif rolling and absf(velocity)<.24:
			rolling=false
			axle_sound.stop()
		var landing:=forecast_contact(p,axis*(velocity+swing_v),dt)
		sight.position=landing+Vector3.UP*.06
		sight.show()
		var miss:=Vector2(landing.x-pad.x,landing.z-pad.z).length()
		seat_glaze.emission_energy_multiplier=.72 if miss<=SEAT_RADIUS else .12
		if miss<=CORE:hint="落点正对石座 · 可以脱钩"
		elif miss<=SEAT_RADIUS:hint="托架能接住灯了"
		else:hint="把青色落点圈移进灯座" if gust_wait>.65 else ("阵风将至 · 留意落点圈" if gust_wait>0. else "横风在推灯 · 看准落点圈")
	else:sight.hide()
	return done

# Match the fall integrator and the three catch surfaces used after release.
func forecast_contact(origin:Vector3,launch:Vector3,dt:float)->Vector3:
	var step:=clampf(dt,1./144.,1./24.)
	var point:=origin
	var v:=launch
	for i in ceili(2./step):
		v.y-=9.8*step
		point+=v*step
		var floor_y:=receiver_height(point)
		if point.y<=floor_y:
			point.y=floor_y
			break
	return point
