shader_type spatial;
render_mode cull_disabled;
varying float sun;
void vertex(){
	vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float free_tip=smoothstep(.65,2.6,VERTEX.y);
	VERTEX.x+=.024*sin(TIME*1.67+world.z*1.7+world.y*2.3)*free_tip;
	VERTEX.z+=.018*cos(TIME*1.1+world.x*1.85+world.y)*free_tip;
	sun=.86+.14*smoothstep(.6,2.8,VERTEX.y);
}
void fragment(){
	vec3 leaf=COLOR.rgb;
	ALBEDO=leaf*sun*(.93+.09*UV.y);
	BACKLIGHT=leaf*.19;
	ROUGHNESS=.79;
	SPECULAR=.22;
}
