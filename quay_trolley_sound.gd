extends Node3D

var wheel:=AudioStreamPlayer3D.new()
var draw:=AudioStreamPlayer3D.new()
var tooth:=0
var initial_pull:=false

func _ready()->void:
	add_child(wheel);add_child(draw)
	wheel.stream=preload("res://audio/quay_ratchet.wav")
	draw.stream=preload("res://audio/quay_hemp_draw.wav")
	for source:AudioStreamPlayer3D in [wheel,draw]:
		source.unit_size=8.;source.max_distance=31.;source.max_db=-4.
	wheel.max_polyphony=3;wheel.volume_db=-10.5;draw.volume_db=-7.5

func reset()->void:
	tooth=0;initial_pull=false
	wheel.stop();draw.stop()

func lift(clock:float)->void:
	if not initial_pull and clock>=.20:
		initial_pull=true;draw.play()

func roll(distance:float,velocity:float)->void:
	var next:=floori(distance/.57)
	if next==tooth:return
	tooth=next
	if absf(velocity)<.12:return
	wheel.pitch_scale=1.+.056*sin(tooth*2.33)+.05*clampf(absf(velocity)/4.,0.,1.)
	wheel.volume_db=-12.2+2.1*clampf(absf(velocity)/3.,0.,1.)
	wheel.play()

func _exit_tree()->void:
	reset()
	wheel.stream=null
	draw.stream=null
