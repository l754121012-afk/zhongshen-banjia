shader_type spatial;
render_mode cull_disabled;
uniform sampler2D mineral:repeat_enable,filter_linear_mipmap_anisotropic;
uniform vec4 brick:source_color=vec4(.62,.39,.25,1.);
varying vec3 stone;
void vertex(){stone=VERTEX;}
void fragment(){
	vec2 section=stone.zy-vec2(0.,1.28);
	float radius=length(section);
	float scan=texture(mineral,stone.zy*.63+stone.x*.28).g;
	float grit=texture(mineral,stone.zy*3.8+stone.x*.37).r;
	float ring=1.-smoothstep(.59,.91,radius+.09*(scan-.5));
	float vaulted=clamp((stone.y-1.2)*1.28,0.,1.);
	float inside=smoothstep(-.31,.63,stone.x);
	float soot=clamp((.34+.59*vaulted)*ring+.68*inside*ring,0.,.9);
	vec3 clay=brick.rgb*(.68+.48*scan+.19*grit);
	float angle=atan(section.y,section.x);
	float kiln_batch=fract(sin(floor(angle*13./3.141593)*8.73+1.4)*341.7);
	clay*=.83+.28*kiln_batch;
	ALBEDO=mix(clay,vec3(.047,.035,.031)*(.65+.70*scan),soot);
	ROUGHNESS=.88+.08*soot;
}
