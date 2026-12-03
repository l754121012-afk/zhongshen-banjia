shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 wood : source_color;
uniform mat4 part_to_truck;
varying vec3 deck;
float hash(float i) { return fract(sin(i * 127.1 + 34.7) * 43758.54); }
void vertex() { deck = (part_to_truck * vec4(VERTEX, 1.0)).xyz; }
void fragment() {
	// Each plank crosses the bed. A knot bends the growth rings on its own plank only.
	float board = floor((deck.x + 3.0175) / .415);
	float across = fract((deck.x + 3.0175) / .415) - .5;
	float seed = hash(board);
	float knot_z = mix(-.92, .90, seed);
	vec2 knot = vec2((across - .17 * sin(board * 2.1)) * 1.05, (deck.z - knot_z) * 1.55);
	float swirl = exp(-dot(knot,knot) * 14.);
	float arc = across * 3.35 + .14 * sin(deck.z * 4. + seed * 6.) + swirl * .82;
	float grain = .5 + .5 * cos(arc * 6.283 + seed * 31.);
	float pore = smoothstep(.68,.98,grain);
	float end = smoothstep(.82,1.15,abs(deck.z));
	float seam = smoothstep(.395,.50,abs(across));
	float knot_eye = (1. - smoothstep(.035,.11,length(knot))) * smoothstep(.18,.68,seed);
	float shine = 1. - smoothstep(.48,1.08,abs(deck.z + .12));
	vec3 oak = wood.rgb * mix(vec3(.67,.59,.54),vec3(1.09,1.02,.90),.57 + .27*grain);
	oak *= 1. - .13 * pore - .24 * seam - .25 * knot_eye;
	oak = mix(oak,vec3(.20,.155,.104),end * (.20 + .12*grain));
	ALBEDO = oak;
	ROUGHNESS = .83 - .18 * shine + .065*pore;
	SPECULAR = .30;
}
