extends Node2D
## Call play_at on a node already in the world canvas. One node displays one impact.

@export var light_color := Color("#ffe7a9")
@export var heavy_color := Color("#ffb86e")

var elapsed := 0.0
var duration := 0.0
var heavy := false


func _ready() -> void:
	hide()
	set_process(false)


func play_at(world_position: Vector2, is_heavy: bool = false) -> void:
	global_position = world_position
	heavy = is_heavy
	duration = 0.24 if heavy else 0.14
	elapsed = 0.0
	show()
	set_process(true)
	queue_redraw()


func _process(delta: float) -> void:
	elapsed += delta
	if elapsed >= duration:
		hide()
		set_process(false)
	else:
		queue_redraw()


func _draw() -> void:
	if duration <= 0.0:
		return
	var progress := clampf(elapsed / duration, 0.0, 1.0)
	var radius := lerpf(3.0, 22.0 if heavy else 12.0, ease(progress, 0.5))
	var ink := heavy_color if heavy else light_color
	ink.a *= 1.0 - progress
	draw_arc(Vector2.ZERO, radius, 0.0, TAU, 32, ink, 2.5 if heavy else 1.5, true)
	if heavy:
		for ray in range(6):
			var direction := Vector2.RIGHT.rotated(ray * TAU / 6.0)
			draw_line(direction * (radius + 2.0), direction * (radius + 6.0), ink, 2.0, true)
