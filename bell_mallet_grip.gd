extends RefCounted

# The mallet always rotates about the same handoff point. The fingers wrap its
# wooden shaft while the back of the palm rolls towards the stationary wrist.
var tool:Node3D
var grasp:Node3D
var wrist_bridge:MeshInstance3D
var holding_arm:Node3D
var relaxed:Array[MeshInstance3D]=[]

func fit(mallet:Node3D)->void:
	tool=mallet
	grasp=preload("res://art/courier_mallet_grasp.glb").instantiate()
	grasp.name="MalletGrip"
	tool.add_child(grasp)
	wrist_bridge=MeshInstance3D.new()
	var shape:=SphereMesh.new()
	shape.radial_segments=16
	shape.rings=8
	wrist_bridge.mesh=shape
	var leather:=StandardMaterial3D.new()
	leather.albedo_color=Color("#936443")
	leather.roughness=.81
	wrist_bridge.material_override=leather
	tool.add_child(wrist_bridge)

func update()->void:
	var owner_arm:Node3D=tool.get_parent() as Node3D if tool.visible else null
	if owner_arm!=holding_arm:
		for old in relaxed:old.show()
		relaxed.clear()
		holding_arm=owner_arm
		if holding_arm:
			for pigment in ["body_9F6B46","body_B68352"]:
				var hand:=holding_arm.find_child(pigment,true,false) as MeshInstance3D
				hand.hide()
				relaxed.append(hand)
	if not holding_arm:return
	var wrist:=tool.to_local(holding_arm.to_global(Vector3(0,-.386,.018)))
	if Vector2(wrist.x,wrist.y).length_squared()>.00001:
		grasp.rotation.z=atan2(-wrist.x,wrist.y)
	var palm:=grasp.transform*Vector3(0,.070,-.018)
	var length:=palm.distance_to(wrist)
	wrist_bridge.position=(wrist+palm)*.5
	if length>.0001:wrist_bridge.quaternion=Quaternion(Vector3.UP,(palm-wrist)/length)
	wrist_bridge.scale=Vector3(.117,length+.085,.108)
