extends RefCounted

# The bank sits below the skyline. The returning bell clears these local wisps
# with the same wavefront that lights the roadside lamps.
var material := ShaderMaterial.new()
var forward_plus := RenderingServer.get_current_rendering_method() == "forward_plus"
var enabled := false

func build(land: Node3D, environment: Environment) -> void:
	if not forward_plus:
		return
	material.shader = preload("res://coastal_mist.gdshader")
	environment.volumetric_fog_density = 0.0
	environment.volumetric_fog_length = 114.0
	environment.volumetric_fog_detail_spread = 1.45
	environment.volumetric_fog_sky_affect = 0.0
	environment.volumetric_fog_temporal_reprojection_amount = .79
	for i in 12:
		var x := 1187.0 + i * 36.0
		var side := 1.0 if i % 3 != 1 else -1.0
		var point: Vector2 = land.road(x, false, side * (12.0 + i % 4 * 3.0))
		var wisp := FogVolume.new()
		wisp.size = Vector3(81.0 + i % 4 * 7.0, 11.5, 42.0)
		wisp.position = land.surface(point) + Vector3.UP * 1.3
		wisp.material = material
		land.add_child(wisp)

func update(environment: Environment, bank: float, cleared_to: float) -> void:
	if not forward_plus:
		return
	var active := bank > .012
	if active != enabled:
		enabled = active
		environment.volumetric_fog_enabled = active
	if active:
		material.set_shader_parameter("weather", smoothstep(.0, .62, bank))
		material.set_shader_parameter("cleared_to", cleared_to)
