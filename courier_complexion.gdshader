shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;

uniform vec4 tint : source_color;
uniform mat4 to_head;
varying vec3 portrait;

void vertex() {
	portrait=(to_head*vec4(VERTEX,1.)).xyz;
}
void fragment() {
	// Coordinates relative to the speaking head pivot, including merged ear meshes.
	vec3 p=vec3(abs(portrait.x),portrait.yz);
	float front=smoothstep(.025,.22,p.z);
	vec2 cheek=(p.xy-vec2(.245,.201))/vec2(.128,.090);
	float warm=exp(-dot(cheek,cheek))*front;
	float ear=smoothstep(.28,.40,p.x)*(1.-smoothstep(.13,.26,p.z));
	float chin=(1.-smoothstep(.03,.18,p.y))*.45;
	float brow=smoothstep(.36,.52,p.y);
	vec3 skin=tint.rgb*mix(vec3(.89,.83,.78),vec3(1.02,1.01,.98),1.-max(chin,brow*.70));
	skin*=mix(vec3(1.),vec3(1.055,.83,.76),max(warm*.82,ear*.57));
	ALBEDO=skin;
	BACKLIGHT=skin*vec3(.18,.064,.035)*(.4+.6*ear);
	ROUGHNESS=.83-.05*front;
	SPECULAR=.23;
}