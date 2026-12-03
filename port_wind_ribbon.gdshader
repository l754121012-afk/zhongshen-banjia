shader_type spatial;
render_mode cull_disabled;

uniform float tension : hint_range(0.0, 1.0) = 0.0;
uniform float phase = 0.0;

void vertex() {
	float free_end = UV.x;
	VERTEX.x -= 0.29 * (1.0 - tension) * free_end * free_end;
	VERTEX.y -= mix(0.59, 0.045, tension) * free_end * free_end;
	VERTEX.y += sin(phase * 9.0 - free_end * 7.0) * (0.018 + tension * 0.065) * free_end;
	VERTEX.z += sin(phase * 6.5 - free_end * 8.5) * (0.035 + tension * 0.12) * free_end;
}

void fragment() {
	float stripe = smoothstep(0.64,0.66,UV.x) * (1.0 - smoothstep(0.78,0.80,UV.x));
	ALBEDO = mix(vec3(0.56,0.065,0.032),vec3(0.91,0.71,0.38),stripe);
	ROUGHNESS = 0.91;
}
