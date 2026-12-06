shader_type spatial;
render_mode cull_disabled;
uniform sampler2D linen:source_color,repeat_enable,filter_linear_mipmap;
instance uniform float lift=0.;
void vertex(){
	float loose=UV.y*UV.y;
	VERTEX.z+=loose*(.051*sin(TIME*3.7+UV.y*3.5)+.068*lift);
	VERTEX.x+=loose*.031*sin(TIME*4.4-UV.y*2.7);
}
void fragment(){
	float fibre=texture(linen,UV*vec2(2.4,2.1)).r;
	float hem=1.-smoothstep(.012,.032,abs(UV.y-.90));
	ALBEDO=mix(vec3(.475,.061,.028)*(.85+.42*fibre),vec3(.737,.427,.185),hem*.75);
	ROUGHNESS=.89;
}
