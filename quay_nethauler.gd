extends Node3D

# The handle, drum and worker share the same crank angle. Geometry for the
# person is first needed as the player rounds the bend into the harbor.
var art:=preload("res://workshop.gd").new()
var drum:Node3D
var grip:Node3D
var hull:Node3D
var worker:Node3D
var hauling_hand:=preload("res://inn_serving_hand.gd").new()
var steady_hand:=preload("res://inn_serving_hand.gd").new()
var netting:ShaderMaterial
var phase:=0.0
var tide:=0.0

func rig(windlass:Node3D,tender:Node3D,net:MeshInstance3D)->void:
	drum=windlass
	hull=tender
	var crank:=Vector3(1.50,0.,0.)
	art.beam(drum,crank,crank+Vector3.UP*.32,.062,"#956946")
	art.beam(drum,crank+Vector3.UP*.32,crank+Vector3(.32,.32,0.),.046,"#715444")
	preload("res://coastal_craft.gd").new().batch(drum)
	# The empty grip carries the hand target independently of the batched mesh.
	grip=art.group(drum,crank+Vector3(.21,.32,0.))
	netting=ShaderMaterial.new()
	netting.shader=preload("res://quay_wet_net.gdshader")
	net.material_override=netting
	art.beam(self,Vector3(-1.49,.91,.39),Vector3(-1.49,1.16,.66),.05,"#7f6551")

func recruit()->void:
	worker=art.courier(self,true)
	worker.name="NetHauler"
	worker.get_node("ArmR").hide()
	worker.get_node("ArmL").hide()
	worker.rotation.y=-PI*.5
	var jacket:=worker.find_child("body_267A73",true,false) as MeshInstance3D
	if jacket:jacket.material_override=preload("res://work_cloth.gd").linen("#4b696c",true)
	hauling_hand.fit(worker,1.)
	steady_hand.fit(worker,-1.)

func _process(dt:float)->void:
	var camera:=get_viewport().get_camera_3d()
	if not is_instance_valid(camera) or camera.global_position.distance_squared_to(global_position)>125.*125.:return
	if not worker:recruit()
	tide=fmod(tide+dt,TAU*100.)
	var effort:=.5+.5*sin(tide*1.18)
	phase=fmod(phase+dt*(.49+1.56*smoothstep(.1,.91,effort)),TAU)
	drum.rotation.x=phase
	var lean:=.035*cos(phase)
	worker.position=Vector3(-.98+lean,.012-.024*effort,1.01)
	worker.rotation.x=-.052-.037*effort
	hauling_hand.reach(worker.to_local(grip.global_position),.94,-.23,-.46)
	steady_hand.reach(worker.to_local(to_global(Vector3(-1.49,1.16,.66))),.79,.09,-.41)
	hull.rotation.z=.020*sin(tide*.94)
	hull.rotation.x=.016*cos(tide*1.13)
	hull.position.y=-.67+.042*sin(tide*1.18)
	netting.set_shader_parameter("draw",effort)
