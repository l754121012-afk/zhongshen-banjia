shader_type spatial;
render_mode cull_disabled;
uniform vec4 ink : source_color = vec4(.91,.80,.60,1.);
float line(vec2 p,vec2 a,vec2 b,float width,float aa) {
	vec2 ab=b-a;
	float d=length(p-a-ab*clamp(dot(p-a,ab)/dot(ab,ab),0.,1.));
	return 1.-smoothstep(width-aa,width+aa,d);
}
void fragment() {
	// The west-wind postmark sits on the metal belt underneath the rear light.
	vec2 p=(UV-.5)*vec2(2.25,1.);
	float aa=clamp(fwidth(p.y),.007,.05);
	float seal=1.-smoothstep(.03-aa,.03+aa,abs(length(p)-.248));
	seal=max(seal,line(p,vec2(-.115,.043),vec2(-.018,-.087),.028,aa));
	seal=max(seal,line(p,vec2(-.018,-.087),vec2(.13,.095),.028,aa));
	p.x=abs(p.x);
	float feather=line(p,vec2(.255,.04),vec2(.91,-.17),.049,aa);
	feather=max(feather,line(p,vec2(.30,.145),vec2(.75,.01),.039,aa));
	feather=max(feather,line(p,vec2(.39,.21),vec2(.61,.16),.027,aa));
	ALBEDO=ink.rgb;
	ROUGHNESS=.60;
	METALLIC=.20;
	ALPHA=max(seal,feather);
}
