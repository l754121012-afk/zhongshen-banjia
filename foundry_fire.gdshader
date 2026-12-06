shader_type spatial;
render_mode cull_disabled, unshaded;
varying vec3 local;
float wave(float x, float t){
	return sin(x*8.7+t*2.9)*.14+sin(x*16.4-t*4.3)*.09+sin(x*29.2+t*7.1)*.047;
}
void vertex(){local=VERTEX;}
void fragment(){
	float x=UV.x*2.-1., y=1.-UV.y;
	float t=TIME;
	float root=max(0.,1.-pow(abs(x),2.7));
	float outer=root*(.55+wave(x+sin(y*8.-t*4.)*.033,t));
	float middle=root*(.34+wave(x+.09,t+.7)*.67);
	float core=root*(.14+wave(x-.1,t*1.18)*.39);
	float edge=1.-smoothstep(outer-.05,outer+.045,y);
	if(edge<.04) discard;
	vec3 heat=mix(vec3(1.,.102,.011),vec3(1.,.49,.055),1.-smoothstep(middle-.06,middle+.055,y));
	heat=mix(heat,vec3(1.,.87,.37),1.-smoothstep(core-.055,core+.05,y));
	ALBEDO=heat*1.72;ALPHA=edge;
}
