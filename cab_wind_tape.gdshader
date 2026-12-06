shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform float draft : hint_range(0.,1.) = 0.;
uniform float breeze : hint_range(0.,1.) = 0.;
uniform float side = 1.;
uniform vec4 cloth : source_color = vec4(.18,.47,.44,1.);
uniform vec4 gold : source_color = vec4(.93,.72,.37,1.);

void vertex(){
	float u=UV.x;
	float taut=clamp(breeze*.40+draft*.60,0.,1.);
	float phase=TIME*(4.+taut*6.)-u*9.+side*1.4;
	float ripple=sin(phase)+.27*sin(phase*1.71);
	// The stitched edge is the pivot. The split ends lift outboard, clear of the bell.
	VERTEX.x-=u*(.21+1.04*taut);
	VERTEX.y+=u*(-.65+.81*taut)+ripple*u*(.064-.025*taut);
	VERTEX.z+=side*u*(.10+.23*taut)+.08*sin(phase+.6)*u;
}
void fragment(){
	float u=UV.x;
	float v=UV.y;
	float hem=1.-smoothstep(.04,.095,min(v,1.-v));
	float chevron=abs(fract(u*2.4-abs(v-.5)*.46+.2)-.5);
	float weave=.97+.03*sin(v*138.)*sin(u*215.);
	float ink=max(hem*.85,1.-smoothstep(.024,.051,chevron));
	vec3 pigment=mix(cloth.rgb,gold.rgb,ink)*weave;
	ALBEDO=pigment;
	ROUGHNESS=.88;
	EMISSION=gold.rgb*ink*draft*draft*.34;
}
