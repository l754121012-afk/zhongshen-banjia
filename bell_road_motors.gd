extends RefCounted

var motors:Array[AudioStreamPlayer3D]=[]

func fit(traffic)->void:
	var idle:=preload("res://audio/passing_freight.wav").duplicate() as AudioStreamWAV
	idle.loop_mode=AudioStreamWAV.LOOP_FORWARD
	idle.loop_end=idle.data.size()/2
	for rig:Node3D in traffic.rigs:
		var motor:=AudioStreamPlayer3D.new()
		motor.stream=idle
		motor.name="FreightEngine"
		motor.position=Vector3(.92,.75,0.)
		motor.unit_size=5.5
		motor.max_distance=43.
		rig.add_child(motor)
		motors.append(motor)

func tick(traffic,camera:Camera3D)->void:
	if not traffic.initialized or not is_instance_valid(camera):return
	for i in motors.size():
		var motor:=motors[i]
		var distance:=motor.global_position.distance_to(camera.global_position)
		if distance>46.:
			if motor.playing:motor.stop()
			continue
		var power:=clampf(float(traffic.pace[i])/7.,0.,1.)
		motor.volume_db=lerpf(-17.,-7.8,power)
		motor.pitch_scale=(.77 if i==0 else .92)+.47*power
		if not motor.playing:motor.play(.73*i)
