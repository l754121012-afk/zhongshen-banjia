shader_type spatial;
varying float span;
void vertex(){ span=length(MODEL_MATRIX[1].xyz); }
void fragment(){
	float angle=TAU*(UV.x*3.+UV.y*span*4.5);
	float fade=1.-smoothstep(.5,2.5,fwidth(angle));
	float twist=.42+.40*cos(angle)*fade;
	ALBEDO=mix(vec3(.037,.047,.038),vec3(.36,.245,.112),twist);
	ROUGHNESS=.91;
	SPECULAR=.19;
}