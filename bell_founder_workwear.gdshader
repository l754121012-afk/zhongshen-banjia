shader_type spatial;
render_mode cull_disabled,diffuse_burley;
uniform bool hair=false;
uniform sampler2D fibre:source_color,filter_linear_mipmap_anisotropic,repeat_enable;
void fragment(){
	float tex=texture(fibre,UV*vec2(5.,2.5)).r;
	if(hair){
		float curls=.50+.50*cos(UV.x*126.+3.0*sin(UV.y*6.+UV.x*25.));
		float silver=.29+.18*curls+.27*tex+.26*COLOR.r;
		ALBEDO=mix(vec3(.108,.080,.061),vec3(.36,.295,.208),silver);
		ROUGHNESS=.87;
	} else {
		float burn=smoothstep(.19,.78,UV.y+.20*sin(UV.x*5.3)+.22*tex);
		float seam=1.-smoothstep(.008,.022,min(abs(UV.x-.035),abs(UV.x-.965)));
		float spots=.5+.5*sin(UV.y*5.+2.5*tex+UV.x*4.);
		vec3 hide=mix(vec3(.174,.080,.046),vec3(.073,.044,.033),burn*(.71+.18*spots));
		ALBEDO=mix(hide*(.79+.34*tex),vec3(.38,.262,.147),seam*.77);
		ROUGHNESS=.63+.19*burn;
	}
	SPECULAR=.24;
}
