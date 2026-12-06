shader_type spatial;
render_mode cull_disabled;
uniform float eye_open=1.;
uniform vec2 glance=vec2(0.);
void vertex(){
	float lid=pow(max(.0001,sin(3.141593*UV.x)),.74);
	VERTEX.y-=(1.-eye_open)*(UV.y-.54)*.077*lid;
	VERTEX.y+=(1.-eye_open)*.028*lid;
}
void fragment(){
	vec2 p=(UV-vec2(.50,.49)-glance)*vec2(2.68,1.);
	float d=length(p);
	vec3 milk=mix(vec3(.53,.45,.34),vec3(.94,.86,.69),smoothstep(.0,.47,UV.y)*.40+.52);
	vec3 iris=mix(vec3(.044,.113,.100),vec3(.18,.25,.17),smoothstep(.15,.48,d));
	vec3 col=mix(milk,iris,1.-smoothstep(.425,.46,d));
	col=mix(col,vec3(.031,.047,.040),1.-smoothstep(.205,.237,d));
	float light=1.-smoothstep(.051,.068,length(p-vec2(-.084,.13)));
	col=mix(col,vec3(.99,.91,.72),light*.93);
	float lid=smoothstep(.86,.96,UV.y)+.29*(1.-smoothstep(.04,.13,UV.y));
	col=mix(col,vec3(.104,.057,.042),clamp(max(lid,1.-smoothstep(.045,.24,eye_open)),0.,1.));
	ALBEDO=col;
	ROUGHNESS=.55;SPECULAR=.28;
}
