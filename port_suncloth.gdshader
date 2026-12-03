shader_type spatial;
render_mode cull_disabled;
uniform float clock_time=0.;
uniform bool ambient_sway=false;
uniform float breeze=0.;
uniform float dye_strength:hint_range(0.,1.)=.67;
uniform vec4 flax:source_color=vec4(.77,.68,.53,1.);
uniform vec4 madder:source_color=vec4(.55,.33,.235,1.);
float drape(vec2 uv,float t) {
	float free_edge=smoothstep(.12,.89,uv.y);
	float belly=sin(uv.x*3.14159);
	return -.14*belly-.07*belly*sin(uv.y*3.14159)
		+free_edge*belly*(.032+.092*abs(breeze))*(.74*sin(uv.x*9.-uv.y*4.+t*2.2)+.26*sin(uv.x*12.-uv.y*6.+t*3.15+.5*breeze));
}
vec3 surface(vec2 uv) {
	float hem=clamp((uv.y-.82)/.18,0.,1.);
	float run=min(uv.y/.82,1.);
	float scallop=.045*(.5-.5*cos(uv.x*8.*6.28318));
	return vec3((uv.x-.5)*4.20,-.42*run+drape(uv,ambient_sway ? TIME : clock_time)-hem*(.23+scallop),1.82*run+.045*hem);
}
void vertex() {
	VERTEX=surface(UV);
	vec3 along=surface(UV+vec2(.002,0.))-VERTEX;
	vec3 across=surface(UV+vec2(0.,.002))-VERTEX;
	NORMAL=normalize(cross(across,along));
}
void fragment() {
	float band=fract(UV.x*4.);
	float sel=smoothstep(.11,.13,band)*(1.-smoothstep(.83,.85,band));
	float pin=1.-smoothstep(.011,.027,abs(band-.055));
	vec2 weave=UV*vec2(470.,251.);
	vec2 detail=1.-smoothstep(vec2(.15),vec2(.5),fwidth(weave));
	float thread=dot(detail,cos(weave*6.28318))*.045;
	float faded=.06*sin(UV.x*32.+UV.y*13.)+.04*cos(UV.x*107.-UV.y*9.);
	ALBEDO=mix(flax.rgb,madder.rgb,sel*dye_strength+pin*.29)*(1.+thread+faded);
	ROUGHNESS=.94; SPECULAR=.18;
}
