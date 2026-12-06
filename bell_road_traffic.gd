extends RefCounted

# Portbound lorries use the positive road shoulder. The two hairpins are part
# of the route, so a parked driver can watch a full round trip without a respawn.
const START:=4.
const PREVIOUS_FINISH:=1551.
const FINISH:=1577. # Turn on the wharf apron, behind westbound departures.
const LANE:=2.85
const STRAIGHT:=FINISH-START
const ARC:=PI*LANE
const LOOP:=2.*(STRAIGHT+ARC)
var art:=preload("res://workshop.gd").new()
var rigs:Array[Node3D]=[]
var tyres:Array[Array]=[]
var wheel_soil:Array[Node3D]=[]
var progress:=[0.,0.]
var pace:=[5.3,6.8]
var lane_shift:=[0.,0.]
var passing:=[false,false]
var locations:=[Vector2.ZERO,Vector2.ZERO]
var landmarks:=[0.,0.]
var directions:=[-1,1]
var initialized:=false

func build(job)->void:
	for i in 2:
		var rig:=art.truck(job)
		rig.name="HillPotteryVan" if i==0 else "HarbourProduceVan"
		rig.scale=Vector3.ONE*.76
		for pigment in ["267875","469995","BC5849","CD7460"]:
			var panel:MeshInstance3D=rig.get_node("body_"+pigment)
			var enamel:=panel.material_override.duplicate() as ShaderMaterial
			var paint:Color
			if i==0:paint=Color("#626d86") if pigment in ["267875","469995"] else Color("#c49c64")
			else:paint=Color("#8b5844") if pigment in ["267875","469995"] else Color("#7e916f")
			enamel.set_shader_parameter("pigment",paint)
			panel.material_override=enamel
		for j in 4:
			var spot:=Vector3(-2.16+float(j%2)*1.07,1.29,(float(j/2)-.5)*.97)
			if i==0:
				var urn:=art.jar(rig,spot,.91 if j%2 else .98,"#ad7156" if j%2 else "#b79164")
				art.ring(urn,Vector3.UP*.74,.38,.026,"#536c6a")
				art.ring(urn,Vector3.UP*.70,.39,.014,"#e3c795")
				art.ring(urn,Vector3.UP*.25,.36,.05,"#b99b6a")
			elif j==0 or j==3:
				fruit_box(rig,spot,j)
			else:art.crate(rig,spot,.93)
		# Lash both rows to the bed, leaving the glazed shoulders and fruit exposed.
		for x:float in [-2.16,-1.09]:
			for side:float in [-1.,1.]:
				art.beam(rig,Vector3(x+.26,1.29,side*1.02),Vector3(x+.11,1.93,side*.62),.024,"#9b8867")
		var wheels:Array=[]
		for part:Node3D in rig.find_children("*","Node3D",true,false):
			if part.is_in_group("wheels"):wheels.append(part)
		var dirt:=preload("res://lorry_wheel_soil.gd").new()
		job.add_child(dirt);dirt.build(art)
		wheel_soil.append(dirt)
		tyres.append(wheels)
		rigs.append(rig)
		rig.hide()

func fruit_box(rig:Node3D,spot:Vector3,seed_value:int)->void:
	var crate:=art.group(rig,spot)
	var wood:=preload("res://dock_joinery.gd").wood("#96734b")
	art.box(crate,Vector3.UP*.22,Vector3(.90,.42,.84),"#694f3d").material_override=wood
	for side:float in [-1.,1.]:
		art.box(crate,Vector3(0,.46,side*.42),Vector3(.94,.14,.045),"#b89c75")
		art.box(crate,Vector3(side*.45,.46,0),Vector3(.045,.14,.84),"#a68b65")
	for j in 5:
		var stacked:=j==4
		var at:=Vector3((j%2-.5)*.36,.48,(j/2-.5)*.35) if not stacked else Vector3(0,.69,0)
		var pear:=art.ball(crate,at,Vector3(.34,.37,.34),"#cda649" if (j+seed_value)%3 else "#b27b3e")
		pear.rotation.z=(j-2)*.09
		if stacked:
			art.beam(crate,at+Vector3.UP*.15,at+Vector3(.03,.24,.015),.021,"#725a3d")
			art.ball(crate,at+Vector3(.087,.212,.02),Vector3(.17,.035,.065),"#61784a").rotation.z=.23

func route(s:float)->Vector2:
	s=fposmod(s,LOOP)
	if s<STRAIGHT:return Vector2(START+s,LANE)
	s-=STRAIGHT
	if s<ARC:return Vector2(FINISH+LANE*sin(s/LANE),LANE*cos(s/LANE))
	s-=ARC
	if s<STRAIGHT:return Vector2(FINISH-s,-LANE)
	s-=STRAIGHT
	return Vector2(START-LANE*sin(s/LANE),-LANE*cos(s/LANE))

func point(job,s:float,shift:float)->Vector2:
	var sample:=route(s)
	return job.land.road(sample.x,false,sample.y+shift)

func time_to_crossing(x:float)->float:
	var soon:=INF
	if not initialized:return soon
	for i in 2:
		var gap:float=(x-landmarks[i])*directions[i]
		if gap>=-2.5 and pace[i]>.1:soon=minf(soon,maxf(0.,gap)/float(pace[i]))
	return soon

func restore_station(along:float,old_finish:float)->float:
	if is_equal_approx(old_finish,FINISH):return fposmod(along,LOOP)
	var straight:=old_finish-START
	var old:=fposmod(along,2.*(straight+ARC))
	if old<=straight:return old
	if old<straight+ARC:
		return straight if old-straight<ARC*.5 else STRAIGHT+ARC+FINISH-old_finish
	return fposmod(old+2.*(FINISH-old_finish),LOOP)

func tick(job,dt:float)->void:
	if rigs.is_empty():return
	if not initialized:
		if job.stage!="drive":return
		var spawn_x:float=clampf(job.pos.x+56.,START+3.,FINISH-3.)
		progress[0]=STRAIGHT+ARC+FINISH-spawn_x
		progress[1]=clampf(job.pos.x-25.,START,FINISH)-START
		# A mill visit or saved journey resumes both real positions.
		var saved=job.record.get("road_lorries",[])
		if saved is Array and saved.size()==2:
			for i in 2:
				var vehicle=saved[i]
				if vehicle is Dictionary:
					progress[i]=restore_station(float(vehicle.get("along",progress[i])),float(vehicle.get("finish",PREVIOUS_FINISH)))
					lane_shift[i]=clampf(float(vehicle.get("shift",0.)),-LANE*2.10,0.)
					pace[i]=clampf(float(vehicle.get("pace",pace[i])),0.,8.)
					passing[i]=bool(vehicle.get("passing",false))
				elif vehicle is float or vehicle is int:
					progress[i]=restore_station(float(vehicle),PREVIOUS_FINISH)
		for i in 2:
			locations[i]=point(job,progress[i],lane_shift[i])
			rigs[i].show()
		initialized=true
	for i in 2:
		var s:float=progress[i]
		var at:=point(job,s,0.)
		var next:=point(job,s+.3,0.)
		var tangent:Vector2=(next-at).normalized()
		var gap:float=(job.pos-at).dot(tangent)
		var lateral:float=absf((job.pos-at).cross(tangent))
		var other:=1-i
		var outbound:=tangent.x>.65
		var same_heading:=Vector2.from_angle(job.yaw).dot(tangent)>.65
		var oncoming:float=(locations[other].x-at.x)*signf(tangent.x)
		var opposing:bool=directions[other]!=int(signf(tangent.x))
		var clear_lane:bool=not opposing or oncoming< -8. or oncoming>68.
		# Leave room to get the entire tail past a moving player before an oncoming van arrives.
		var pass_time:=2.5+(maxf(gap,0.)+9.)/maxf(1.,6.8-maxf(0.,job.speed))
		var opening:bool=not opposing or oncoming< -8. or oncoming>(6.8+float(pace[other]))*pass_time
		# Overtake only along the marked lower-valley straight, away from the crossing.
		var shepherd=job.get("encounters")
		var goats_on_road:bool=shepherd and shepherd.herd_age>=0. and shepherd.herd_age<8. and absf(at.x-shepherd.HERD)<27.
		var may_pass:bool=not goats_on_road and outbound and at.x>150. and at.x<214. and clear_lane and same_heading and absf(job.speed)<4.8
		if not passing[i] and may_pass and opening and gap>(2.2 if lane_shift[i]<-.6 else 4.4) and gap<19. and lateral<3.7:passing[i]=true
		if passing[i] and (gap< -8. or ((at.x>=221. or not clear_lane) and gap>6.)):passing[i]=false
		var target_shift:float=-LANE*2.10 if passing[i] else 0.
		var previous_shift:float=lane_shift[i]
		lane_shift[i]=move_toward(lane_shift[i],target_shift,dt*2.4)
		var aligned:float=absf((job.pos-point(job,s,lane_shift[i])).cross(tangent))
		var cruise:=5.3 if i==0 else 6.8
		if gap>0. and gap<19. and aligned<2.48:
			cruise=minf(cruise,clampf((gap-6.65)*.63,0.,cruise))
		if goats_on_road:
			var vehicle_center:=point(job,s,lane_shift[i])
			for goat:Node3D in shepherd.goats:
				var offset:=Vector2(goat.position.x,goat.position.z)-vehicle_center
				var ahead:=offset.dot(tangent)
				if ahead>0. and ahead<17. and absf(offset.cross(tangent))<1.91:
					cruise=minf(cruise,maxf(0.,(ahead-3.8)*.60))
		var walkers=job.get("road_walkers")
		if walkers and walkers.crossing_occupied():
			var ahead:float=(walkers.CROSS_X-at.x)*signf(tangent.x)
			if ahead>0. and ahead<18.:cruise=minf(cruise,maxf(0.,(ahead-5.)*.68))
		pace[i]=move_toward(pace[i],cruise,dt*(5.6 if cruise<pace[i] else 1.65))
		var step:float=pace[i]*dt
		s=fposmod(s+step/maxf(1.,at.distance_to(next)/.3),LOOP)
		var proposed:=point(job,s,lane_shift[i])
		var proposed_axis:=(point(job,s+.4,lane_shift[i])-point(job,s-.4,lane_shift[i])).normalized()*1.27
		var previous_axis:=Vector2.from_angle(-rigs[i].rotation.y)*1.27
		var player_blocked:=closes_into(locations[i],previous_axis,proposed,proposed_axis,job.pos,Vector2.from_angle(job.yaw)*1.65,2.44)
		var van_blocked:=closes_into(locations[i],previous_axis,proposed,proposed_axis,locations[other],Vector2.from_angle(-rigs[other].rotation.y)*1.27,2.12)
		if player_blocked or van_blocked:
			s=progress[i];step=0.;pace[i]=0.
			# At walking pace the driver can still take the last few centimetres
			# of steering clearance before moving forward past the stopped truck.
			var side_only:=point(job,s,lane_shift[i])
			if closes_into(locations[i],previous_axis,side_only,previous_axis,job.pos,Vector2.from_angle(job.yaw)*1.65,2.44) or closes_into(locations[i],previous_axis,side_only,previous_axis,locations[other],Vector2.from_angle(-rigs[other].rotation.y)*1.27,2.12):
				lane_shift[i]=previous_shift
		progress[i]=s
		at=point(job,s,lane_shift[i])
		var fore:=point(job,s+.4,lane_shift[i])
		var aft:=point(job,s-.4,lane_shift[i])
		var ground:Vector3=job.land.surface(at)
		var axis:Vector3=job.land.surface(fore)-job.land.surface(aft)
		var rig:=rigs[i]
		rig.rotation=Vector3(0.,-atan2(axis.z,axis.x),atan2(axis.y,Vector2(axis.x,axis.z).length()))
		rig.position=ground
		for tyre:Node3D in tyres[i]:tyre.rotation.z-=step/.40
		wheel_soil[i].roll(job,rig,at,pace[i],dt)
		locations[i]=at;landmarks[i]=at.x;directions[i]=int(signf(axis.x))

func snapshot()->Array:
	var state:Array=[]
	if initialized:
		for i in 2:
			state.append({"along":progress[i],"finish":FINISH,"shift":lane_shift[i],"pace":pace[i],"passing":passing[i]})
	return state

func closes_into(from:Vector2,old_axis:Vector2,to:Vector2,new_axis:Vector2,at:Vector2,other_axis:Vector2,radius:float)->bool:
	if to.distance_squared_to(at)>45.:return false
	var next:=Geometry2D.get_closest_points_between_segments(to-new_axis,to+new_axis,at-other_axis,at+other_axis)
	var gap:=next[0].distance_squared_to(next[1])
	if gap>=radius*radius:return false
	var current:=Geometry2D.get_closest_points_between_segments(from-old_axis,from+old_axis,at-other_axis,at+other_axis)
	return gap+.000001<current[0].distance_squared_to(current[1])

# Short capsules match the rounded footprint of each lorry. An already
# touching driver may reverse or steer outward without getting pinned.
func blocks_move(from:Vector2,to:Vector2,yaw:float)->bool:
	if not initialized or from.is_equal_approx(to):return false
	var axle:=Vector2.from_angle(yaw)*1.65
	for i in rigs.size():
		var at:Vector2=locations[i]
		var other_axle:=Vector2.from_angle(-rigs[i].rotation.y)*1.27
		if closes_into(from,axle,to,axle,at,other_axle,2.28):return true
	return false
