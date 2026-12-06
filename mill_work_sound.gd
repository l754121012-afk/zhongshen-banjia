extends Node

var valve: AudioStreamPlayer3D
var hoist: AudioStreamPlayer3D
var stone: AudioStreamPlayer3D
var waiting_for_hoist := false

func place(anchor: Node3D, stream: AudioStreamWAV, gain: float) -> AudioStreamPlayer3D:
	var player := AudioStreamPlayer3D.new()
	anchor.add_child(player)
	player.stream = stream
	player.unit_size = 9.
	player.max_distance = 42.
	player.volume_db = gain
	return player

func build(land) -> void:
	valve = place(land.people.valve, preload("res://audio/mill_valve_breath.wav"), -5.)
	hoist = place(land.winding, preload("res://audio/mill_hoist_catch.wav"), -2.)
	stone = place(land.people.mill_stones[0], preload("res://audio/mill_stone_grind.wav"), -12.)

func release() -> void:
	valve.play()
	waiting_for_hoist = true

func tick(land, stage: String) -> void:
	if not is_instance_valid(valve):
		return
	if stage not in ["awaken", "visit", "signed"]:
		waiting_for_hoist = false
		if stone.playing:
			stone.stop()
		return
	if waiting_for_hoist and land.feed_age >= .93:
		waiting_for_hoist = false
		hoist.play()
	var drive := smoothstep(1.13, 1.96, land.result_blend)
	if drive > 0. and land.target_result == 2.:
		stone.volume_db = lerpf(-26., -4., drive)
		stone.pitch_scale = lerpf(.68, 1., drive)
		if not stone.playing:
			stone.play()
	elif stone.playing:
		stone.stop()

func _exit_tree() -> void:
	waiting_for_hoist = false
	for source: AudioStreamPlayer3D in [valve, hoist, stone]:
		if is_instance_valid(source):
			source.stop()
			source.stream = null