shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 wood : source_color;
uniform sampler2D timber : filter_linear_mipmap_anisotropic, repeat_disable;
uniform mat4 part_to_truck;
varying vec3 deck;

void vertex() {
	deck = (part_to_truck * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float unit = (deck.x + 3.0175) / .415;
	float board = floor(unit);
	float across = fract(unit);
	float strip = mod(board * 7.0 + 3.0, 16.0);
	float along = (deck.z + 1.18) / 2.36;
	float flip = mod(board, 2.0);
	vec2 uv = vec2(.025 + .95 * mix(along, 1.0 - along, flip),
		(strip + .09 + .82 * across) / 16.0);
	vec3 scan = texture(timber, uv).rgb;
	float aged = clamp((scan.r - .24) * 1.66, .035, 1.);
	float seam = 1.0 - smoothstep(.012,.065,min(across,1.-across));
	float endgrain = smoothstep(.78,1.15,abs(deck.z));
	float runner = 1.0 - smoothstep(.045,.22,abs(abs(deck.z)-.68));
	vec3 oak = mix(vec3(.094,.052,.030), vec3(.41,.265,.146), aged);
	oak *= mix(.85,1.08,clamp(wood.r,0.,1.));
	oak = mix(oak, vec3(.285,.224,.163), endgrain * .44);
	oak *= 1.0 - .32 * seam;
	oak += vec3(.047,.027,.012) * runner * scan.r;
	vec2 nail = vec2((across-.5)*.415, abs(deck.z)-1.015);
	float metal = 1.0 - smoothstep(.020,.032+fwidth(nail.y),length(nail));
	ALBEDO = mix(oak,vec3(.072,.064,.049),metal);
	ROUGHNESS = mix(.62 + .27 * scan.g - .12 * runner,.48,metal);
	METALLIC = metal*.45;
	SPECULAR = .31;
	AO = 1.0 - .18*seam;
}
