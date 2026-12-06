extends Node3D

const Daylight:=preload("res://island_daylight.gd")

var atmosphere:Environment
var daylight:DirectionalLight3D
var original_sun_angle:Vector3
var use_original_grade:=false
var original_contrast:=1.
var original_saturation:=1.
var original_ao:=false
var original_ao_intensity:=1.
var original_ao_radius:=1.
var ground
var contacts:Array[MeshInstance3D]=[]
var contact_ink:ShaderMaterial
var ambient:Color
var fog:Color
var light:Color
var sun_power:float
var ambient_power:float
var fog_density:float
var blend:=0.
var sky_ink:=ShaderMaterial.new()
var porch_bounce:=OmniLight3D.new()
const WHEELS:=[Vector3(-1.89,.54,-1.19),Vector3(-1.89,.54,1.19),Vector3(2.20,.54,-1.19),Vector3(2.20,.54,1.19)]

func build(sun:DirectionalLight3D,environment:Environment,map)->void:
	daylight=sun;atmosphere=environment;ground=map
	original_sun_angle=sun.rotation_degrees
	use_original_grade=environment.adjustment_enabled
	original_contrast=environment.adjustment_contrast
	original_saturation=environment.adjustment_saturation
	original_ao=environment.ssao_enabled
	original_ao_intensity=environment.ssao_intensity
	original_ao_radius=environment.ssao_radius
	ambient=environment.ambient_light_color;fog=environment.fog_light_color;light=sun.light_color
	sun_power=sun.light_energy;ambient_power=environment.ambient_light_energy;fog_density=environment.fog_density
	var dome:=MeshInstance3D.new()
	var sphere:=SphereMesh.new()
	sphere.radius=245.;sphere.height=490.;sphere.radial_segments=40;sphere.rings=18
	dome.mesh=sphere
	sky_ink.shader=preload("res://lodge_morning_sky.gdshader")
	sky_ink.render_priority=-110
	dome.material_override=sky_ink
	dome.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(dome)
	add_child(porch_bounce)
	porch_bounce.position=ground.surface(Vector2(2.9,8.9))+Vector3.UP*1.65
	porch_bounce.light_color=Color("#ffddb4")
	porch_bounce.omni_range=6.3
	porch_bounce.omni_attenuation=1.35
	porch_bounce.light_energy=0.
	var shader:=Shader.new()
	shader.code="""
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform float density;
void fragment(){
	vec2 d=UV*2.-1.;
	float soil=exp(-4.6*dot(d,d))*(1.-smoothstep(.70,1.,length(d)));
	ALBEDO=vec3(.043,.048,.042);
	ALPHA=soil*density;
}
"""
	contact_ink=ShaderMaterial.new();contact_ink.shader=shader
	for axle in WHEELS.size()+1:
		var patch:=MeshInstance3D.new()
		var plane:=PlaneMesh.new()
		plane.size=Vector2(1.27,.82) if axle<WHEELS.size() else Vector2(6.45,2.85)
		patch.mesh=plane
		patch.material_override=contact_ink.duplicate()
		patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(patch);contacts.append(patch)
	hide()

func sample_height(p:Vector2)->float:
	var h:float=ground.ground(p)
	if absf(p.x-3.)<4.90 and absf(p.y-9.)<2.90:h=maxf(h,.091)
	return h

func follow(dt:float,truck:Node3D,road_view:bool,airborne:bool,breakfast_shift:=false)->void:
	var p:=Vector2(truck.global_position.x,truck.global_position.z)
	var target:=1.-smoothstep(32.,49.,p.distance_to(ground.LODGE)) if road_view else 0.
	blend=move_toward(blend,target,dt*3.)
	# One sun bearing for the breakfast drive, including the road outside
	# the village. Nearby changes in haze never rotate the truck's shadow.
	daylight.rotation_degrees=Vector3(-37.,Daylight.BREAKFAST_BEARING,0.) if road_view and breakfast_shift else original_sun_angle
	if blend==0. and target==0. and not visible:return
	daylight.light_color=light.lerp(Color("#ffead0"),blend*.5)
	daylight.light_energy=lerpf(sun_power,sun_power*1.015,blend)
	atmosphere.ambient_light_color=ambient.lerp(Color("#c0ccda"),blend)
	atmosphere.ambient_light_energy=lerpf(ambient_power,ambient_power*1.04,blend)
	atmosphere.fog_light_color=fog.lerp(Color("#b7cbd6"),blend*.83)
	atmosphere.fog_density=lerpf(fog_density,fog_density*.53,blend)
	atmosphere.adjustment_enabled=use_original_grade or blend>.001
	atmosphere.adjustment_contrast=lerpf(original_contrast,1.12,blend)
	atmosphere.adjustment_saturation=lerpf(original_saturation,1.14,blend)
	# Near contacts at the foot of the press, table and wheels share the same daylight.
	atmosphere.ssao_enabled=original_ao or blend>.002
	atmosphere.ssao_intensity=lerpf(original_ao_intensity if original_ao else 0.,1.56,blend)
	atmosphere.ssao_radius=lerpf(original_ao_radius,.83,blend)
	porch_bounce.light_energy=blend*.61
	sky_ink.set_shader_parameter("strength",blend)
	visible=blend>.001
	if not visible:return
	var forward:=Vector3(cos(truck.rotation.y),0,-sin(truck.rotation.y))
	for i in contacts.size():
		var center:=truck.global_position if i==WHEELS.size() else truck.to_global(WHEELS[i])
		var flat:=Vector2(center.x,center.z)
		var height:=sample_height(flat)
		var normal:=Vector3(sample_height(flat-Vector2(.16,0))-sample_height(flat+Vector2(.16,0)),.32,sample_height(flat-Vector2(0,.16))-sample_height(flat+Vector2(0,.16))).normalized()
		var along:=forward.slide(normal).normalized()
		var piece:=contacts[i]
		piece.visible=not airborne
		if airborne:continue
		piece.global_transform=Transform3D(Basis(along,normal,along.cross(normal)),Vector3(center.x,height+.018,center.z))
		var ink:ShaderMaterial=piece.material_override
		var weight:=.35 if i==WHEELS.size() else .64*(1.-smoothstep(.12,.52,center.y-.535-height))
		ink.set_shader_parameter("density",weight*blend)
