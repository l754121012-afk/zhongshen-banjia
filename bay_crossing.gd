extends RefCounted
## Navigable landmarks share the position of the road or landing they announce.
var deck:Node3D
var rotor:Node3D
var cord:Node3D
var progress:=0.
var trim:=0.
var start:=Vector2.ZERO
const EMBARK:=.28
const DISEMBARK:=.68
const SAMPLES:=100
var floor_y:=PackedFloat32Array()
var walls:Array[AABB]=[]
var pilot_lamp:Node3D
var lamp_claimed:=false
var waiting_at_lamp:=false
var throttle_released:=false
const LAMP_STOP:=DISEMBARK

func alongside()->bool:
	return absf(progress-LAMP_STOP)<.047

func mount_lamp(truck:Node3D,transfer:=false)->void:
	if not is_instance_valid(pilot_lamp):return
	var previous:=pilot_lamp.global_position
	pilot_lamp.reparent(truck,false)
	pilot_lamp.position=Vector3(.82,2.18,1.12)
	pilot_lamp.rotation=Vector3.ZERO
	lamp_claimed=true
	waiting_at_lamp=false
	if transfer:
		var socket:=pilot_lamp.position
		pilot_lamp.global_position=previous
		var lift:=pilot_lamp.create_tween()
		lift.tween_property(pilot_lamp,"position",socket+Vector3.UP*.45,.48).set_trans(Tween.TRANS_SINE)
		lift.tween_property(pilot_lamp,"position",socket,.22)

func make_lamp_station(land)->void:
	var a=land.a
	var berth:=position_at(land,LAMP_STOP)
	var axis:Vector3=(position_at(land,LAMP_STOP+.002)-berth).normalized()
	var side:=Vector3(-axis.z,0,axis.x).normalized()
	var pier=a.group(land,berth+side*7.8)
	pier.rotation.y=-atan2(axis.z,axis.x)
	a.box(pier,Vector3(0,-.46,0),Vector3(7.5,.6,4.4),"#76604b")
	for x:float in [-2.9,2.9]:
		for z:float in [-1.5,1.5]:a.cyl(pier,Vector3(x,-2.1,z),.27,.23,4.6,"#765b47",8)
	a.box(pier,Vector3(0,1.3,.65),Vector3(3.9,2.7,2.1),"#52776e")
	a.tile_roof(pier,Vector3(0,2.85,.65),5.,3.4)
	a.beam(pier,Vector3(-1.9,0,-1.5),Vector3(-1.9,3.8,-1.5),.15,"#6a513c")
	a.beam(pier,Vector3(-1.9,3.65,-1.5),Vector3(.15,3.65,-2.15),.13,"#6a513c")
	a.beam(pier,Vector3(.15,3.65,-2.15),Vector3(.15,2.1,-2.15),.035,"#846e4d")
	pilot_lamp=a.group(pier,Vector3(.15,1.13,-2.15))
	a.cyl(pilot_lamp,Vector3.ZERO,.37,.31,.19,"#8a6d45",10)
	var globe=a.ball(pilot_lamp,Vector3.UP*.42,Vector3(.57,.77,.57),"#ffcf69")
	var amber:=StandardMaterial3D.new();amber.albedo_color=Color("#ffe5a0")
	amber.emission_enabled=true;amber.emission=Color("#ffba48");amber.emission_energy_multiplier=2.4
	globe.material_override=amber
	# A fixed harbour light identifies the landing even after the pilot
	# lends the small travelling lamp to a driver.
	# The pilot house sits on the end of a masonry mole. Follow the ferry
	# lane on its outside so the retaining wall never crosses the deck.
	var coping:Vector3=pier.global_position+side*2.0
	for i in range(1,21):
		var t:=lerpf(LAMP_STOP,1.,i/20.)
		var lane:=plan(land,t)
		var ahead:=plan(land,minf(1.,t+.004))-plan(land,t-.004)
		var edge:Vector2=lane+ahead.normalized().orthogonal()*9.8
		var height:=maxf(land.inlet.level+.8,land.surface(edge).y+.25)
		var next:=Vector3(edge.x,height,edge.y)
		var midpoint:=coping.lerp(next,.5)
		var foot:float=land.inlet.level-3.2
		var wall=a.box(land,Vector3(midpoint.x,(foot+midpoint.y)*.5,midpoint.z),Vector3(coping.distance_to(next)+.35,midpoint.y-foot,3.6),"#ad9771")
		wall.rotation.y=-atan2(next.z-coping.z,next.x-coping.x)
		coping=next
	a.cyl(pier,Vector3(1.2,-1.7,.25),5.8,4.5,3.7,"#ae9b79",10)
	var tower=a.group(pier,Vector3(2.6,0,.4))
	tower.scale=Vector3(1.72,1.6,1.72)
	a.cyl(tower,Vector3.UP*7.,1.58,1.02,14.,"#e8cf9d",10)
	a.cyl(tower,Vector3.UP*11.8,1.13,1.10,1.35,"#a05237",10)
	a.cyl(tower,Vector3.UP*14.1,1.54,1.54,.4,"#77543c",10)
	var lens=a.cyl(tower,Vector3.UP*15.25,.96,.96,2.,"#ffc768",10)
	lens.material_override=amber
	for index in 6:
		var angle:=index*TAU/6.
		a.cyl(tower,Vector3(cos(angle),15.25,sin(angle)),.085,.085,2.1,"#604837",6)
	a.cyl(tower,Vector3.UP*16.7,1.55,.15,1.25,"#875039",10)
	a.cyl(pilot_lamp,Vector3.UP*.85,.39,.19,.23,"#80623c",10)
	var glow:=OmniLight3D.new();glow.light_color=Color("#ffcf84");glow.omni_range=5.;glow.light_energy=1.3;pilot_lamp.add_child(glow)


func register(land,body:MeshInstance3D,solid:bool=true)->void:
	var box:AABB=body.global_transform*body.get_aabb()
	walls.append(box)
	if solid:
		land.block(Vector2(box.get_center().x,box.get_center().z),minf(box.size.x,box.size.z)*.5+.35)

func plan(land,t:float)->Vector2:
	var near_slip:Vector2=land.road(land.WATCH,true,2.)
	var far_slip:Vector2=land.road(land.FAR_QUAY,true,2.)
	var left_x:float=land.WATCH+7.
	var right_x:float=land.FAR_QUAY-5.
	var cast_off:=Vector2(left_x,land.inlet.coast_z(land,left_x)+8.)
	var tie_up:=Vector2(right_x,land.inlet.coast_z(land,right_x)+8.)
	if t<EMBARK:return near_slip.lerp(cast_off,t/EMBARK)
	if t>DISEMBARK:return tie_up.lerp(far_slip,inverse_lerp(DISEMBARK,1.,t))
	var u:=inverse_lerp(EMBARK,DISEMBARK,t)
	return cast_off.lerp(tie_up,u)+Vector2(0.,4.*sin(PI*u))
func water_depth(land,t:float)->float:
	var p:=plan(land,t)
	return land.inlet.level-land.surface(p).y

func survey(land)->void:
	floor_y.resize(SAMPLES+1)
	for i in SAMPLES+1:
		var t:=float(i)/SAMPLES
		var p:=plan(land,t)
		var axis:Vector2=(plan(land,minf(1.,t+.003))-plan(land,maxf(0.,t-.003))).normalized()
		var level:float=land.inlet.level+.46
		for across:float in [-3.1,-1.5,0.,1.5,3.1]:
			level=maxf(level,land.surface(p+axis.orthogonal()*across).y+.32)
		floor_y[i]=level
	for i in range(1,SAMPLES+1):
		floor_y[i]=maxf(floor_y[i],floor_y[i-1]-.22*plan(land,float(i)/SAMPLES).distance_to(plan(land,float(i-1)/SAMPLES)))
	for i in range(SAMPLES-1,-1,-1):
		floor_y[i]=maxf(floor_y[i],floor_y[i+1]-.22*plan(land,float(i)/SAMPLES).distance_to(plan(land,float(i+1)/SAMPLES)))


func build(land)->void:
	survey(land)
	start=plan(land,0.)
	make_lamp_station(land)
	var a=land.a
	var mill=land.site(land.road(431.,false,-20.))
	mill.scale=Vector3(1.51,1.40,1.51)
	mill.rotation.y=1.04
	register(land,a.cyl(mill,Vector3.UP*9.,4.,2.5,22.,"#cfb98b",8))
	a.cyl(mill,Vector3.UP*21.,3.4,.22,4.2,"#935d48",8)
	rotor=a.group(mill,Vector3(-3.45,17.,0))
	a.cyl(mill,Vector3.UP*13.3,3.52,3.52,.46,"#9f7d59",12)
	for i in 4:
		var spar=a.group(rotor,Vector3.ZERO)
		spar.rotation.x=i*PI*.5
		a.box(spar,Vector3(0,5.1,0),Vector3(.24,10.3,.24),"#57493e")
		a.box(spar,Vector3(0,7.0,1.13),Vector3(.16,6.7,2.28),"#eddcb3")
		for rib in 4:
			a.box(spar,Vector3(-.13,4.4+rib*1.73,1.12),Vector3(.10,.13,2.36),"#997853")
	var arch=land.site(land.road(land.WATCH,true,17.))
	# Paired sheers and the asymmetric red yard are readable above the tree line.
	a.beam(arch,Vector3(-4,-2,0),Vector3(0,20,0),.47,"#664d3b")
	a.beam(arch,Vector3(4,-2,0),Vector3(0,20,0),.47,"#664d3b")
	a.beam(arch,Vector3(0,18,-.3),Vector3(0,19,10),.22,"#624638")
	cord=a.group(arch,Vector3(0,18,1))
	for i in 8:
		a.box(cord,Vector3(0,-(8-i)*.37,i+.5),Vector3(.18,(8-i)*.74,1.04),"#ae4838" if i%3 else "#ca5842")
	# Split limewashed landing, visible from the upstream road and the deck.
	var landing=land.site(land.road(land.FAR_QUAY+10.,true))
	var exit_axis:Vector2=land.road(land.FAR_QUAY+11.,true)-land.road(land.FAR_QUAY+9.,true)
	landing.rotation.y=-exit_axis.angle()
	for side:float in [-1.,1.]:
		register(land,a.cyl(landing,Vector3(0,5.3,side*5.8),1.05,.65,12.5,"#e5d7ac",8))
		a.cyl(landing,Vector3(0,10.8,side*5.8),.8,.72,1.3,"#457c77",8)
	a.beam(landing,Vector3(0,10.7,-5.8),Vector3(0,10.7,5.8),.32,"#655139")
	var pass_site=land.site(land.road(1112.,false,15.))
	for side:float in [-1.,1.]:
		var pier=a.box(pass_site,Vector3(0,11.,side*5.),Vector3(4.8,28.,4.5),"#d3bc92")
		pier.rotation.x=side*.12
		register(land,pier)
	a.beam(pass_site,Vector3(0,22,-5.),Vector3(0,22,5.),.74,"#805a3c")
	a.cyl(pass_site,Vector3(0,18.,0),2.7,1.1,4.2,"#927147",12)
	deck=a.group(land,Vector3.ZERO)
	# The open centre takes the bell truck. The pilot works in the outboard
	# cabin opposite the lamp pier, keeping both loading ends visible.
	for sign_:float in [-1.,1.]:
		a.box(deck,Vector3(0,-.60,sign_*2.93),Vector3(11.1,.92,.9),"#365e5d")
		a.box(deck,Vector3(0,-.25,sign_*3.38),Vector3(10.6,.18,.09),"#eee0bd")
		for end_:float in [-1.,1.]:
			var bow=a.box(deck,Vector3(end_*5.18,-.50,sign_*2.95),Vector3(1.38,.75,.85),"#547876")
			bow.rotation.z=end_*.22
	a.box(deck,Vector3(-1.8,-.13,-3.90),Vector3(4.8,.48,2.10),"#5c7168")
	a.box(deck,Vector3(-1.8,1.16,-3.89),Vector3(3.75,2.42,1.92),"#e3d7b4")
	a.box(deck,Vector3(-1.8,2.52,-3.89),Vector3(4.58,.24,2.44),"#447871")
	for x:float in [-2.92,-1.82,-.72]:
		a.box(deck,Vector3(x,1.71,-2.91),Vector3(.83,.84,.064),"#406364")
		a.box(deck,Vector3(x,1.71,-4.87),Vector3(.83,.84,.064),"#406364")
	a.cyl(deck,Vector3(-3.18,3.68,-3.83),.11,.08,2.32,"#8f6946",9)
	a.box(deck,Vector3(-2.64,4.5,-3.83),Vector3(1.12,.61,.07),"#bb5d39")
	a.box(deck,Vector3(0,-.52,0),Vector3(10.,.95,6.4),"#634c38")
	for i in 16:a.box(deck,Vector3(-4.72+i*.63,-.04,0),Vector3(.60,.15,6.35),"#b18a5a" if i%3 else "#9f794e")
	for z:float in [-2.9,2.9]:
		for x:float in [-4.,4.]:a.cyl(deck,Vector3(x,.65,z),.16,.16,1.5,"#805a39",8)
		a.beam(deck,Vector3(-4.,1.25,z),Vector3(4.,1.25,z),.08,"#c5ad82")
	start=plan(land,0.)
	deck.position=position_at(land,EMBARK)
	var facing:=plan(land,EMBARK+.003)-plan(land,EMBARK)
	deck.rotation.y=-facing.angle()
	for ends:Vector2 in [Vector2(.14,EMBARK),Vector2(DISEMBARK,.96)]:
		var boards:=SurfaceTool.new()
		boards.begin(Mesh.PRIMITIVE_TRIANGLES)
		boards.set_smooth_group(-1)
		var previous:=PackedVector3Array()
		for i in 41:
			var t:=lerpf(ends.x,ends.y,i/40.)
			var at:=position_at(land,t)
			var axis:=position_at(land,t+.001)-position_at(land,t-.001)
			var right:=Vector3(-axis.z,0,axis.x).normalized()*2.96
			var ring:=PackedVector3Array([at-right,at+right,at+right-Vector3.UP*.28,at-right-Vector3.UP*.28])
			if i>0:
				var shade:=Color("#a38964") if i%2 else Color("#b69b75")
				for edge in 4:
					var n:=(edge+1)%4
					for vert:Vector3 in [previous[edge],ring[n],ring[edge],previous[edge],previous[n],ring[n]]:
						boards.set_color(shade if edge==0 else Color("#765d46"))
						boards.add_vertex(vert)
			if i%7==2:
				for sign_:float in [-.83,.83]:
					var top:=at+right*sign_
					var foot:float=land.surface(Vector2(top.x,top.z)).y-.4
					if top.y-foot>.55:a.cyl(land,Vector3(top.x,(top.y+foot)*.5,top.z),.22,.20,top.y-foot,"#80634a",8)
			previous=ring
		boards.generate_normals()
		var ribbon:=MeshInstance3D.new()
		ribbon.mesh=boards.commit()
		var wood:=StandardMaterial3D.new();wood.vertex_color_use_as_albedo=true;wood.cull_mode=BaseMaterial3D.CULL_DISABLED
		ribbon.material_override=wood;land.add_child(ribbon)

func position_at(land,t:float)->Vector3:
	var p:=plan(land,t)
	var drift:=smoothstep(EMBARK,EMBARK+.09,t)*(1.-smoothstep(DISEMBARK-.09,DISEMBARK,t))
	p.y+=trim*drift
	var i:=mini(floori(t*SAMPLES),SAMPLES-1)
	var h:=lerpf(floor_y[i],floor_y[i+1],t*SAMPLES-i)
	if t<.08:
		p+=(start-plan(land,0.))*(1.-smoothstep(0.,.08,t))
		h=land.surface(p).y
	if t>.96:h=lerpf(h,land.surface(p).y,smoothstep(.96,1.,t))
	if t>=.08 and t<.14:h=lerpf(land.surface(p).y,h,smoothstep(.08,.14,t))
	return Vector3(p.x,h,p.y)

func animate(clock:float)->void:
	rotor.rotation.x=clock*.31
	cord.rotation.x=.035*sin(clock*1.3)

func steer(job,dt:float,input:Vector2)->void:
	var sector:=floori(progress*6.)
	trim=clampf(trim+input.x*dt*4.,-2.,2.)
	var was:=progress
	if waiting_at_lamp:
		if input.y<=.01:throttle_released=true
		if input.y<-.01 or (input.y>.01 and throttle_released):waiting_at_lamp=false
	if not waiting_at_lamp:
		progress=clampf(progress+input.y*dt*.057,0.,1.)
		if not lamp_claimed and was<LAMP_STOP and progress>=LAMP_STOP:
			progress=LAMP_STOP;waiting_at_lamp=true;throttle_released=false;job.save()
	var p:=position_at(job.land,progress)
	var nose:=position_at(job.land,minf(1.,progress+.002))-position_at(job.land,maxf(0.,progress-.002))
	job.yaw=atan2(nose.z,nose.x)
	job.pos=Vector2(p.x,p.z)
	var boat_t:=clampf(progress,EMBARK,DISEMBARK)
	deck.position=position_at(job.land,boat_t)
	var boat_axis:=position_at(job.land,boat_t+.001)-position_at(job.land,boat_t-.001)
	deck.rotation.y=-atan2(boat_axis.z,boat_axis.x)
	job.truck.position=p+Vector3.UP*.06;job.truck.rotation=Vector3(0,-job.yaw,atan2(nose.y,Vector2(nose.x,nose.z).length()))
	if floori(progress*6.)!=sector and progress<1.:job.save()
	if progress>=1.:
		job.pos=plan(job.land,1.);job.yaw=(job.land.road(job.land.FAR_QUAY+3.,true)-job.land.road(job.land.FAR_QUAY,true)).angle()
		job.truck.position=job.land.surface(job.pos);job.truck.rotation.y=-job.yaw
		deck.position=position_at(job.land,DISEMBARK)
		job.switch("drive")

func clear_eye(land,focus:Vector3,wanted:Vector3)->Vector3:
	var eye:=wanted
	for i in range(2,11):
		var t:=float(i)/10.
		var ray:=focus.lerp(eye,t)
		var floor:float=land.surface(Vector2(ray.x,ray.z)).y+.65
		if ray.y<floor:eye.y+=(floor-ray.y)/t
	for wall in walls:
		var hit=wall.grow(.32).intersects_segment(focus,eye)
		if hit is Vector3 and not wall.has_point(focus):
			eye=hit+(focus-hit).normalized()*.16
	return eye
