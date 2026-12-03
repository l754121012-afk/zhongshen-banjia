shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform vec4 pigment : source_color;
uniform mat4 part_to_truck;
varying vec3 body;
void vertex() { body = (part_to_truck * vec4(VERTEX,1.0)).xyz; }
void fragment() {
	// Sheltered joints retain the deep lacquer; sun and chalk dust dull the upper shoulders.
	float side = smoothstep(.64,1.15,abs(body.z));
	float lower = (1.-smoothstep(.61,1.17,body.y)) * side;
	float weather = .5+.28*sin(body.z*2.9+body.y*.62)+.16*sin(body.x*3.1-body.z*4.8);
	vec3 clean = pigment.rgb * (.94 + .10*weather);
	vec3 dusty = mix(clean,vec3(.32,.224,.135),.24);
	ALBEDO = mix(clean,dusty,lower);
	ROUGHNESS = .36 + .11*weather + .21*lower;
	METALLIC = .15;
	SPECULAR = .48;
	CLEARCOAT = .44 * (1.-lower*.76);
	CLEARCOAT_ROUGHNESS = .34;
}
