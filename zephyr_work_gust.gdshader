shader_type spatial;
render_mode cull_disabled,unshaded,depth_draw_never;
uniform float front=0.;
uniform vec4 tint:source_color=vec4(.84,.87,.66,1.);
void fragment(){
	float d=front-UV.x;
	float breath=smoothstep(-.027,.025,d)*(1.-smoothstep(.09,.31,d));
	float hem=1.-abs(UV.y*2.-1.);
	ALBEDO=tint.rgb*1.26;
	ALPHA=breath*hem*.81;
}