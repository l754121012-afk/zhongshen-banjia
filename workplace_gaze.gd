extends RefCounted

var head:Node3D
var rest:=Vector3.ZERO
var last_tick:=-1.

func fit(actor:Node3D)->void:
	head=actor.find_child("Gaze",true,false) as Node3D
	if head:rest=head.rotation

func watch(target:Vector3,clock:float,strength:float)->void:
	if head==null:return
	var local:=head.get_parent_node_3d().to_local(target)-head.position
	var dt:=clampf(clock-last_tick,0.,.1) if last_tick>=0. and clock>=last_tick else .1
	last_tick=clock
	var yaw:=clampf(atan2(local.x,local.z),-.53,.53)
	var pitch:=clampf(-atan2(local.y,Vector2(local.x,local.z).length()),-.35,.42)
	var weight:=1.-exp(-dt*8.)
	head.rotation.y=lerp_angle(head.rotation.y,rest.y+yaw*strength,weight)
	head.rotation.x=lerp_angle(head.rotation.x,rest.x+pitch*strength,weight)
