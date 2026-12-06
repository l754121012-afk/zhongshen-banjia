extends RefCounted

var puffs:Array[MeshInstance3D]=[]
var marks:Array[MeshInstance3D]=[]
var ages:=PackedFloat32Array()
var mark_ages:=PackedFloat32Array()
var drift:Array[Vector3]=[]
var puff_index:=0
var mark_index:=0
var distance:=0.
var trace_distance:=0.
var job
var angle_fn:Callable
var grounded_fn:Callable
var tail_glass:Array[MeshInstance3D]=[]
var cover:Node3D
var last_lamp_state:=-1

func build(owner_job,angle:Callable=Callable(),grounded:Callable=Callable())->void:
	job=owner_job
	cover=job.truck.get_node_or_null("StormCover")
	angle_fn=angle
	grounded_fn=grounded
	var art:=preload("res://workshop.gd").new()
	var lens:=ShaderMaterial.new()
	lens.shader=preload("res://westwind_tail_lens.gdshader")
	for side:float in [-1.,1.]:
		var socket:=art.cyl(job.truck,Vector3(-3.10,.86,.90*side),.135,.135,.07,"#776242",24)
		socket.rotation.z=PI*.5
		art.ring(socket,Vector3.UP*.042,.113,.014,"#d7b98a")
		var glass:=art.ball(socket,Vector3.UP*.051,Vector3(.21,.078,.21),"#a44532")
		glass.material_override=lens
		tail_glass.append(glass)
	var dust:=ShaderMaterial.new()
	dust.shader=preload("res://wheel_dust.gdshader")
	var earth:=ShaderMaterial.new()
	earth.shader=preload("res://wheel_tread.gdshader")
	var tread:=PlaneMesh.new()
	tread.size=Vector2(.71,.172)
	for i in 20:
		var puff:=art.ball(job,Vector3.ZERO,Vector3.ONE*.1,"#b3a077",true)
		puff.material_override=dust
		puff.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		puff.hide()
		puffs.append(puff)
		ages.append(2.)
		drift.append(Vector3.ZERO)
	for i in 36:
		var mark:=MeshInstance3D.new()
		mark.mesh=tread
		mark.material_override=earth
		mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		job.add_child(mark)
		mark.hide()
		marks.append(mark)
		mark_ages.append(9.)

func airborne()->void:
	distance=0.
	trace_distance=0.

func update(dt:float,meters:float,kind:int)->void:
	if cover: cover.set_draught(job.speed)
	var gas:=int(Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP))-int(Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN))
	var braking:bool=(gas<0 and job.speed>=-.08) or (gas>0 and job.speed<-.08)
	var lamp_state:=2 if braking else (1 if job.speed<-.15 else 0)
	if lamp_state!=last_lamp_state:
		for glass in tail_glass:glass.set_instance_shader_parameter("signal",float(lamp_state))
		last_lamp_state=lamp_state
	var angle:float=angle_fn.call() if angle_fn.is_valid() else job.heading
	var grounded:bool=grounded_fn.call() if grounded_fn.is_valid() else not job.airborne
	if grounded and absf(job.speed)>3.3 and kind!=3:
		distance+=meters
		trace_distance+=meters
		if distance>(.74 if kind==2 else .99):
			distance=0.
			for side:float in [-1.,1.]:
				var puff:=puffs[puff_index]
				puff.position=job.to_local(job.truck.to_global(Vector3(-1.94,.12,side*1.11)))
				ages[puff_index]=0.
				drift[puff_index]=Vector3(-cos(angle)*.45,.51,sin(angle)*.45)+Vector3(.14,.04,.32)*side
				puff.show()
				puff_index=(puff_index+1)%puffs.size()
		if trace_distance>.77 and kind in [1,2]:
			trace_distance=0.
			for side:float in [-1.,1.]:
				leave_tread(angle,side)
	else:
		airborne()
	for i in puffs.size():
		var puff:=puffs[i]
		if not puff.visible:continue
		ages[i]+=dt
		var t:=ages[i]/.78
		if t>=1.:
			puff.hide()
			continue
		puff.position+=drift[i]*dt
		puff.scale=Vector3(1.48,.74,1.05)*(.16+.51*t)
		puff.set_instance_shader_parameter("density",.48*(1.-t)*(1.-t)*smoothstep(0.,.12,t))
	for i in marks.size():
		if not marks[i].visible:continue
		mark_ages[i]+=dt
		if mark_ages[i]>7.:
			marks[i].hide()
		elif mark_ages[i]>4.5:
			marks[i].set_instance_shader_parameter("opacity",.36*(1.-smoothstep(4.5,7.,mark_ages[i])))

func leave_tread(angle:float,side:float)->void:
	var foot:Vector3=job.to_local(job.truck.to_global(Vector3(-2.04,0.,side*1.11)))
	var p:=Vector2(foot.x,foot.z)
	var dx:float=job.land.ground(p-Vector2.RIGHT*.35)-job.land.ground(p+Vector2.RIGHT*.35)
	var dz:float=job.land.ground(p-Vector2.DOWN*.35)-job.land.ground(p+Vector2.DOWN*.35)
	var normal:=Vector3(dx,.70,dz).normalized()
	var forward:=Vector3(cos(angle),0.,-sin(angle)).slide(normal).normalized()
	var mark:=marks[mark_index]
	# Dimensions belong to the plane so aligning its basis never expands a tread.
	mark.basis=Basis(forward,normal,forward.cross(normal))
	mark.position=Vector3(foot.x,job.land.ground(p)+.018,foot.z)
	mark.set_instance_shader_parameter("opacity",.36)
	mark.show()
	mark_ages[mark_index]=0.
	mark_index=(mark_index+1)%marks.size()
