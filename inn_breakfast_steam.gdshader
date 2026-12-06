shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
void vertex(){
	vec3 world=(MODEL_MATRIX*vec4(0.,0.,0.,1.)).xyz;
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(vec4(INV_VIEW_MATRIX[0].xyz,0.),vec4(INV_VIEW_MATRIX[1].xyz,0.),vec4(INV_VIEW_MATRIX[2].xyz,0.),vec4(world,1.));
}
void fragment(){
	float rise=1.-UV.y;
	float fade=smoothstep(.01,.21,rise)*(1.-smoothstep(.49,1.,rise));
	float a=0.;
	for(int i=0;i<2;i++){
		float f=float(i);
		float phase=rise*7.-TIME*1.65+f*2.7;
		float center=.37+f*.16+.09*rise*sin(phase)+.105*rise*rise;
		float width=.036+rise*.074;
		a+=exp(-pow((UV.x-center)/width,2.))*(.54+.31*sin(phase+rise*6.));
	}
	ALBEDO=vec3(.91,.83,.67);
	ALPHA=.169*a*fade;
}
