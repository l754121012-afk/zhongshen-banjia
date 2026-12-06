shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 pigment : source_color;
uniform mat4 part_to_truck;
uniform bool roof_panel = false;
varying vec3 body;

void vertex() {
	body = (part_to_truck * vec4(VERTEX,1.0)).xyz;
}

void fragment() {
	float side = smoothstep(.64,1.15,abs(body.z));
	float lower = (1.0 - smoothstep(.60,1.30,body.y)) * side;
	float bloom = .5 + .22*sin(body.z*5.3 + body.x*1.4) + .16*cos(body.x*3.7-body.y);
	vec3 paint = pigment.rgb * vec3(.77,.87,.82) * (.83 + .16 * bloom);
	float top = roof_panel ? smoothstep(2.45,2.58,body.y) : 0.;
	float edge = abs(body.z);
	float pin = (1.-smoothstep(.017,.035,abs(edge-.97)))
		+ (1.-smoothstep(.007,.016,abs(edge-.89)));
	float fade = smoothstep(1.0,2.1,body.x) * (1.-smoothstep(2.44,2.65,body.x));
	vec3 roof = mix(pigment.rgb*vec3(.68,.60,.54),vec3(.39,.13,.068),.42*bloom);
	paint = mix(paint,roof,top);
	paint = mix(paint,vec3(.64,.47,.265),top * pin * (.65+.30*fade));
	paint = mix(paint,vec3(.134,.099,.061),lower * (.22 + .18*bloom));
	ALBEDO = paint*mix(vec3(1.07,1.04,.99),vec3(.82,.82,.77),lower);
	ROUGHNESS = .38 + .13*bloom + .22*lower + .05*top;
	METALLIC = .23;
	SPECULAR = .53;
	CLEARCOAT = .58 * (1.-lower*.75);
	CLEARCOAT_ROUGHNESS = .31 + .15*top;
}
