shader_type spatial;
render_mode cull_disabled;
uniform sampler2D rock : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
	vec2 uv=vec2((p.x*.85+p.z*.61)*.14,(p.y+.16*p.x)*.15);
	float chips=texture(rock,uv).g;
	float seam=sin(p.y*2.2+p.x*.26+p.z*.12+chips*2.8);
	float ledge=smoothstep(-.88,-.6,seam);
	vec3 cool=vec3(.17,.182,.18);
	vec3 warm=vec3(.49,.385,.265);
	ALBEDO=mix(cool,warm,.2+.52*chips+.23*ledge)*(.78+.38*COLOR.r);
	ROUGHNESS=.96;EMISSION=ALBEDO*.07;
}
