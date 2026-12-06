shader_type spatial;
render_mode unshaded, cull_disabled;
void fragment(){
	float r=length((UV-.5)*2.);
	ALBEDO=vec3(.065,.042,.025);
	ALPHA=.43*(1.-smoothstep(.49,1.,r));
}
