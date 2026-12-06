extends RefCounted

# Outdoor keys are calibrated in linear scene light; each region supplies
# its map bearing. Fog used as a gameplay signal overrides the clear density.
const SUN:=Color("#ffdfa7")
const FILL:=Color("#a6c6eb")
const HAZE:=Color("#a6c1d5")
const DIRECT:=1.66
const INDIRECT:=.335
const CLEAR_DENSITY:=.0018
const ALTITUDE:=-32.
const FOUNDRY_BEARING:=52.
const MILL_BEARING:=-45.
const EAST_ROAD_BEARING:=125.
const BREAKFAST_BEARING:=105.
const SKY_TOP:=Color("#447ea9")
const SKY_RIM:=Color("#acd6df")
const SKY_GROUND:=Color("#93a99f")

static func install(sun:DirectionalLight3D,env:Environment,bearing:float)->ShaderMaterial:
	var sky:=ShaderMaterial.new()
	sky.shader=preload("res://island_day_sky.gdshader")
	env.sky=Sky.new()
	env.sky.sky_material=sky
	env.background_mode=Environment.BG_SKY
	set_sky(sky,0.)
	sun.rotation_degrees=Vector3(ALTITUDE,bearing,0.)
	sun.light_color=SUN
	sun.light_energy=DIRECT
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=100.
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=FILL
	env.ambient_light_energy=INDIRECT
	env.fog_enabled=true
	env.fog_density=CLEAR_DENSITY
	env.fog_light_color=HAZE
	env.fog_sky_affect=.16
	env.fog_aerial_perspective=.23
	env.ssao_enabled=RenderingServer.get_current_rendering_method()=="forward_plus"
	env.ssao_radius=.94
	env.ssao_intensity=1.38
	env.adjustment_enabled=true
	env.adjustment_contrast=1.15
	env.adjustment_saturation=1.14
	return sky

static func set_sky(sky:ShaderMaterial,twilight:float)->void:
	sky.set_shader_parameter("zenith",SKY_TOP.lerp(Color("#626eaa"),twilight))
	sky.set_shader_parameter("horizon",SKY_RIM.lerp(Color("#f2b18c"),twilight))
	sky.set_shader_parameter("ground",SKY_GROUND.lerp(Color("#ac9da5"),twilight))
	sky.set_shader_parameter("cloud_shade",Color("#aabacb").lerp(Color("#968ba1"),twilight))
	sky.set_shader_parameter("cloud_lit",Color("#f6ebd5").lerp(Color("#eac9aa"),twilight))
