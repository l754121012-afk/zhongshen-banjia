extends RefCounted

var outside:=false

func can_park(job)->bool:
	if job.stage!="drive" or absf(job.speed)>.8:return false
	var offset:float=job.pos.y-job.land.center(job.pos.x)
	return job.pos.x>=241. and job.pos.x<=256. and offset>=4.35 and offset<9.5

func door(job)->Vector2:
	var forward:=Vector2.from_angle(job.yaw)
	var side:=forward.orthogonal()
	if side.y<0.:side=-side
	return job.pos+forward*.88+side*2.18

func use(job)->bool:
	if outside:
		if job.porter.distance_to(door(job))<2.25:
			outside=false
			job.worker.hide()
			job.truck.get_node("Driver").show()
			job.audio.set_scene("road")
			job.save()
		job.update_hud()
		return true
	if not can_park(job):return false
	job.speed=0.;job.velocity=Vector2.ZERO;job.chassis.reset()
	job.porter=door(job)
	job.move_porter(job.porter,1.,false)
	job.truck.get_node("Driver").hide()
	job.worker.show()
	job.audio.set_scene("yard")
	outside=true
	job.save();job.update_hud()
	return true

func tick(job,dt:float,input:Vector2)->void:
	var view:Camera3D=job.get_viewport().get_camera_3d()
	var forward:=Vector2(-view.global_basis.z.x,-view.global_basis.z.z).normalized()
	var right:=Vector2(view.global_basis.x.x,view.global_basis.x.z).normalized()
	var step:Vector2=(forward*input.y+right*input.x).limit_length(1.)*3.15*dt
	var next:Vector2=job.porter+step
	next.x=clampf(next.x,226.,271.)
	var centre:float=job.land.center(next.x)
	next.y=clampf(next.y,centre+4.1,centre+15.)
	var local:Vector3=job.truck.to_local(job.land.surface(next))
	if absf(local.x)<3.05 and absf(local.z)<1.41:next=job.porter
	if not job.land.valid(next):next=job.porter
	job.move_porter(next,dt,false)

func recover(job,was_outside:bool)->void:
	outside=was_outside and can_park(job)
	if outside:
		job.truck.get_node("Driver").hide()
		job.worker.show()
		job.worker.position=job.land.surface(job.porter)
		job.audio.set_scene("yard")

func camera_offset(job,at:Vector3,scale_hint:=1.)->Vector3:
	# Keep the road, parked truck and walker in the same downhill view.
	# The uphill embankment rises above the standing character near the orchard.
	var offset:=Vector3(-6.2,4.65,1.8)*scale_hint
	for i in range(1,9):
		var t:=float(i)/8.
		var sample:=Vector2(at.x+offset.x*t,at.z+offset.z*t)
		var ground:Vector3=job.land.surface(sample)
		offset.y=maxf(offset.y,(ground.y+.94-at.y)/t)
	return offset
