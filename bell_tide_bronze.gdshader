shader_type spatial;
render_mode cull_disabled;
uniform vec4 bronze : source_color = vec4(0.63,0.43,0.24,1.0);
uniform vec4 patina : source_color = vec4(0.23,0.39,0.34,1.0);
uniform vec4 polish : source_color = vec4(0.88,0.70,0.39,1.0);
uniform float answer_strength : hint_range(0.0,1.0) = 0.0;
varying vec3 local_pos;
void vertex(){local_pos=VERTEX;}
void fragment(){
	float y=local_pos.y;
	float angle=atan(local_pos.z,local_pos.x);
	float tide=angle*7.;
	float ridge=0.286+0.057*sin(tide+0.78*sin(tide));
	float trace=abs(y-ridge);
	float aa=max(0.003,fwidth(trace)*0.65);
	float rim=1.-smoothstep(0.010-aa,0.010+aa,trace);
	float belt=smoothstep(0.19,0.21,y)*(1.-smoothstep(.377,.39,y));
	float pool=smoothstep(-.012,.013,ridge-y)*belt;
	float pits=sin(9.*angle+13.*y+1.4*sin(6.*angle-17.*y))*sin(21.*y-5.*angle);
	vec3 base=mix(bronze.rgb,patina.rgb,clamp(.31+.18*pits+.56*pool,0.,1.));
	float shine=max(rim*belt,(1.-smoothstep(.012,.042,abs(y-.105)))*.92);
	float shoulder=smoothstep(.70,.93,y)*(1.-smoothstep(1.,1.16,y));
	float flute=.5+.5*cos(12.*angle);
	base=mix(base,patina.rgb,(1.-flute)*shoulder*.55);
	shine=max(shine,shoulder*pow(flute,4.)*.58);
	// Fine lathe marks disappear in the driving camera before they alias.
	float finish=sin(y*432.)*(1.-smoothstep(.001,.006,fwidth(y)));
	float chased=rim*belt;
	ALBEDO=mix(base*vec3(.88,.93,.89),polish.rgb*vec3(1.12,1.05,.96),shine);
	METALLIC=mix(.46,.73,shine);
	ROUGHNESS=clamp(.51+.085*pits+.025*finish-.20*shine,.24,.74);
	EMISSION=vec3(.60,.32,.12)*answer_strength*chased*.85;
}
