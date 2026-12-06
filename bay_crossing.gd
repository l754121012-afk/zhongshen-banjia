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
const LAMP_STOP:=.64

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
	a.cyl(pilot_lamp,Vector3.UP*.85,.39,.19,.23,"#80623c",10)
	var glow:=OmniLight3D.new();glow.light_color=Color("#ffcf84");glow.omni_range=5.;glow.light_energy=1.3;pilot_lamp.add_child(glow)


func register(land,body:MeshInstance3D,solid:bool=true)->void:
	var box:AABB=body.global_transform*body.get_aabb()
	walls.append(box)
	if solid:
		land.block(Vector2(box.get_center().x,box.get_center().z),minf(box.size.x,box.size.z)*.5+.35)

func plan(land,t:float)->Vector2:
	var x:=lerpf(land.WATCH,862.,t)
	var shoulder:=2.+52.*smoothstep(.09,EMBARK,t)*(1.-smoothstep(DISEMBARK,1.,t))
	return land.road(x,true,shoulder)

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
	register(land,a.cyl(mill,Vector3.UP*9.,4.,2.5,22.,"#cfb98b",8))
	a.cyl(mill,Vector3.UP*21.,3.4,.22,4.2,"#935d48",8)
	rotor=a.group(mill,Vector3(-2.9,17.,0))
	for i in 4:
		var spar=a.group(rotor,Vector3.ZERO)
		spar.rotation.x=i*PI*.5
		a.box(spar,Vector3(0,5.1,0),Vector3(.24,10.3,.24),"#57493e")
		a.box(spar,Vector3(0,6.8,1.0),Vector3(.16,6.4,2.),"#eddcb3")
	var arch=land.site(land.road(land.WATCH,true,17.))
	# Paired sheers and the asymmetric red yard are readable above the tree line.
	a.beam(arch,Vector3(-4,-2,0),Vector3(0,20,0),.47,"#664d3b")
	a.beam(arch,Vector3(4,-2,0),Vector3(0,20,0),.47,"#664d3b")
	a.beam(arch,Vector3(0,18,-.3),Vector3(0,19,10),.22,"#624638")
	cord=a.group(arch,Vector3(0,18,1))
	for i in 8:
		a.box(cord,Vector3(0,-(8-i)*.37,i+.5),Vector3(.18,(8-i)*.74,1.04),"#ae4838" if i%3 else "#ca5842")
	# Split limewashed landing, visible from the upstream road and the deck.
	var landing=land.site(land.road(870.,true,17.))
	for side:float in [-1.,1.]:
		register(land,a.cyl(landing,Vector3(0,5.3,side*3.6),1.05,.65,12.5,"#e5d7ac",8))
		a.cyl(landing,Vector3(0,10.8,side*3.6),.8,.72,1.3,"#457c77",8)
	a.beam(landing,Vector3(0,10.7,-3.6),Vector3(0,10.7,3.6),.32,"#655139")
	var middle:=plan(land,.48)
	var along:Vector2=(plan(land,.49)-plan(land,.47)).normalized()
	var span=land.site(middle)
	span.rotation.y=-along.angle()
	span.position.y=land.inlet.level
	for side:float in [-1.,1.]:
		register(land,a.box(span,Vector3(0,3.,side*18.),Vector3(3.5,15.,4.5),"#a59579"))
		a.beam(span,Vector3(0,4.,side*17.),Vector3(0,11.,side*10.),.78,"#d2bfa1")
	register(land,a.box(span,Vector3(0,12.,0),Vector3(2.8,1.2,43.),"#c5ac87"),false)
	var pass_site=land.site(land.road(1112.,false,15.))
	for side:float in [-1.,1.]:
		var pier=a.box(pass_site,Vector3(0,11.,side*5.),Vector3(4.8,28.,4.5),"#d3bc92")
		pier.rotation.x=side*.12
		register(land,pier)
	a.beam(pass_site,Vector3(0,22,-5.),Vector3(0,22,5.),.74,"#805a3c")
	a.cyl(pass_site,Vector3(0,18.,0),2.7,1.1,4.2,"#927147",12)
	deck=a.group(land,Vector3.ZERO)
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
		job.pos=plan(job.land,1.);job.yaw=(job.land.road(865.,true)-job.land.road(862.,true)).angle()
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
