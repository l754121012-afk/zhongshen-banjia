extends Node

# Render through a separate camera while looking around. Scripted tracking and
# collision/input calculations keep their own continuously updated camera.
var source:Camera3D
var orbit:Camera3D
var dragging:=false
var previous_mouse:=Input.MOUSE_MODE_VISIBLE
var previous_position:=Vector2.ZERO
var yaw:=0.
var elevation:=0.
var radius:=10.
var blend:=0.
var focus:=Vector3.ZERO
var aim_offset:=Basis.IDENTITY
var travelled:=0.
var previous_anchor:=Vector3.ZERO
var new_drag:=false
const RETURN_DISTANCE:=6.
const RETURN_SECONDS:=2.

func _ready()->void:
	name="FreeLook"
	process_mode=Node.PROCESS_MODE_ALWAYS
	process_priority=100

func scene_camera()->Camera3D:
	var current:=get_viewport().get_camera_3d()
	if is_instance_valid(orbit) and current==orbit and is_instance_valid(source):return source
	return current

func eligible(cam:Camera3D)->bool:
	if not is_instance_valid(cam) or get_tree().paused:return false
	var job=cam.get_parent()
	if not job.can_process() or job.has_node("ArrivalFilm") or job.get("pause_panel")==true:return false
	for key in ["board","office","waybill","harbour_charter","statement"]:
		var panel=job.get(key)
		if is_instance_valid(panel) and panel.is_visible_in_tree():return false
	var chart=job.get("chart")
	if is_instance_valid(chart) and chart.visible and (not "large" in chart or chart.large):return false
	var spring=job.get("spring")
	if is_instance_valid(spring) and spring.active:
		return not spring.chart.visible and not spring.testing and spring.inspection<=0. and spring.transfer<=0. and spring.ceremony<=0. and spring.admire<=0.
	var stage=job.get("stage")
	var fare=job.get("fare_scene")
	if is_instance_valid(fare) and fare.active():return false
	if stage=="sail" and job.has_method("watching_steps"):
		if (job.bread_landing.age>=0. and absf(job.speed)<1.8) or job.watching_steps() or job.watching_kiln() or job.lamp_landing_age>=0. or job.lamp_offer or not job.intro_finished():return false
		if is_instance_valid(job.wishes) and job.wishes.reading:return false
	return stage in ["mill_lane","drive","pickup","porter_load","porter_drop","yard","altar","depot","sea","upper","hill","lock","sail","visit"]

func pivot(cam:Camera3D)->Vector3:
	var job=cam.get_parent()
	if job.get("layby") and job.layby.outside:return job.worker.global_position+Vector3.UP
	if job.has_method("cell_world"):
		match job.stage:
			"depot":return job.courier.global_position+Vector3.UP
			"sea","upper","lock":return job.ferry.global_position+Vector3.UP
			"hill":return job.truck.global_position+Vector3.UP
	if job.get("stage")=="visit" and is_instance_valid(job.get("visitor")):return job.visitor.global_position+Vector3.UP
	if job.get("stage") in ["porter_load","porter_drop"] and is_instance_valid(job.get("porter")):return job.porter.follow_anchor
	if job.get("stage") in ["yard","altar"] and is_instance_valid(job.get("worker")):return job.worker.global_position+Vector3.UP
	if is_instance_valid(job.get("boat")):return job.boat.global_position+Vector3.UP
	if job.get("camera_initialized")==true:return job.camera_focus
	if is_instance_valid(job.get("truck")):return job.truck.global_position+Vector3.UP
	return cam.global_position-cam.global_basis.z*10.

func _input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_RIGHT:
		if event.pressed and not dragging and eligible(scene_camera()):
			begin_drag()
			get_viewport().set_input_as_handled()
		elif not event.pressed and dragging:
			release_mouse()
			get_viewport().set_input_as_handled()
	elif dragging and event is InputEventMouseMotion:
		var delta:Vector2=event.screen_relative if event.screen_relative!=Vector2.ZERO else event.relative
		if delta.length_squared()<.25:return
		if new_drag:
			start_orbit()
			new_drag=false
		yaw=wrapf(yaw-delta.x*.005,-PI,PI)
		elevation=clampf(elevation+delta.y*.004,deg_to_rad(5.),deg_to_rad(78.))
		get_viewport().set_input_as_handled()

func begin_drag()->void:
	source=scene_camera()
	new_drag=true
	previous_position=get_viewport().get_mouse_position()
	previous_mouse=Input.mouse_mode
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
	dragging=true

func start_orbit()->void:
	var rendered:=get_viewport().get_camera_3d().global_transform
	focus=pivot(source)
	var offset:=rendered.origin-focus
	radius=maxf(.01,offset.length())
	yaw=atan2(offset.x,offset.z)
	elevation=asin(clampf(offset.y/radius,-1.,1.))
	aim_offset=Basis.looking_at(-offset,Vector3.UP).inverse()*rendered.basis
	blend=1.
	travelled=0.
	if not is_instance_valid(orbit):
		orbit=Camera3D.new()
		add_child(orbit)
		orbit.global_transform=source.global_transform
		orbit.fov=source.fov;orbit.near=source.near;orbit.far=source.far
		orbit.cull_mask=source.cull_mask;orbit.environment=source.environment
		orbit.attributes=source.attributes;orbit.keep_aspect=source.keep_aspect
		orbit.make_current()

func release_mouse(keep_view:=true)->void:
	if not dragging:return
	dragging=false
	if keep_view and is_instance_valid(orbit) and is_instance_valid(source) and source.is_inside_tree():
		previous_anchor=pivot(source)
	elif keep_view:
		source=null
	Input.mouse_mode=previous_mouse
	if is_inside_tree() and previous_mouse==Input.MOUSE_MODE_VISIBLE:get_viewport().warp_mouse(previous_position)

func finish()->void:
	release_mouse(false)
	if is_instance_valid(orbit):
		if is_inside_tree() and orbit.current and is_instance_valid(source) and source.is_inside_tree():source.make_current()
		orbit.queue_free()
	orbit=null;source=null;blend=0.

func _process(dt:float)->void:
	if not is_instance_valid(orbit):
		if dragging and (not eligible(source) or scene_camera()!=source):finish()
		return
	if not eligible(source) or not orbit.current:
		finish();return
	var anchor:=pivot(source)
	if not dragging:
		var movement:=anchor-previous_anchor
		travelled+=Vector2(movement.x,movement.z).length()
		previous_anchor=anchor
		if travelled>=RETURN_DISTANCE:blend=move_toward(blend,0.,dt/RETURN_SECONDS)
	if blend<=0.:finish();return
	focus=focus.lerp(anchor,1.-exp(-18.*dt))
	var direction:=Vector3(sin(yaw)*cos(elevation),sin(elevation),cos(yaw)*cos(elevation))
	var eye:=focus+direction*radius
	var terrain=source.get_parent().get("land")
	if is_instance_valid(terrain) and terrain.has_method("ground"):
		eye.y=maxf(eye.y,terrain.ground(Vector2(eye.x,eye.z))+.55)
	var target:=Transform3D(Basis.looking_at(focus-eye,Vector3.UP)*aim_offset,eye)
	var rendered:=source.global_transform.interpolate_with(target,smoothstep(0.,1.,blend))
	var job:=source.get_parent()
	if job.get("ferry_story")==true and is_instance_valid(terrain):
		rendered.origin=job.crossing.clear_eye(terrain,anchor,rendered.origin)
	orbit.global_transform=rendered

func _notification(what:int)->void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT or what==NOTIFICATION_WM_WINDOW_FOCUS_OUT:finish()

func _exit_tree()->void:
	finish()
