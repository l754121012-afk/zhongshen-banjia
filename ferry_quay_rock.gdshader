shader_type spatial;
render_mode cull_disabled;
varying vec3 pt;
varying float skyward;

void vertex(){
	pt=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	skyward=(MODEL_NORMAL_MATRIX*NORMAL).y;
}
void fragment(){
	float height=pt.y;
	float rise=height*4.2+pt.x*.15-pt.z*.22+.085*sin(pt.z*3.);
	float joint=exp(-20.*abs(fract(rise)-.52));
	float beds=.5+.5*sin(rise*3.2+.48*sin(pt.x));
	float dry=smoothstep(-.34,.28,height+.05*sin(pt.x*2.+pt.z));
	float wall=1.-smoothstep(.78,.96,skyward);
	float grit=.5+.5*sin(pt.z*17.+pt.x*12.)*sin(pt.x*8.-pt.y*12.);
	vec3 mineral=mix(vec3(.115,.142,.157),vec3(.225,.228,.210),beds*.64+dry*.31);
	vec3 stone=mix(mineral,vec3(.32,.30,.248),smoothstep(.84,.98,skyward));
	ALBEDO=stone*(.78+.22*dry)*(.91+.09*grit)*(1.-.40*wall*joint)*mix(vec3(.9),COLOR.rgb+.49,.46);
	ROUGHNESS=mix(.39,.94,dry);
}
