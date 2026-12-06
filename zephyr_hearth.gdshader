shader_type spatial;
render_mode cull_disabled,unshaded;
uniform float heat=0.;
float hash21(vec2 p){
	return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);
}
float noise21(vec2 p){
	vec2 i=floor(p),u=fract(p);
	u=u*u*(3.-2.*u);
	return mix(mix(hash21(i),hash21(i+vec2(1.,0.)),u.x),mix(hash21(i+vec2(0.,1.)),hash21(i+1.),u.x),u.y);
}
void fragment(){
	vec2 p=vec2(UV.x,1.-UV.y);
	float time=TIME*1.47;
	float pulse=noise21(vec2(p.x*5.1,time*.76));
	float bend=noise21(vec2(p.x*3.9,p.y*4.1-time*1.91))-.5;
	vec2 eddy=vec2(p.x*5.6+bend*p.y*1.65+.24*sin(time*1.8+p.y*6.),p.y*2.6-time*1.9);
	float tongue=noise21(eddy)*.61+noise21(eddy*2.4)*.29+noise21(eddy*4.7)*.10;
	float edge=smoothstep(0.,.14,p.x)*smoothstep(0.,.15,1.-p.x);
	float fuel=heat*edge*(.95+.23*pulse);
	float field=tongue*.83+.34-p.y/max(.018,fuel);
	float body=smoothstep(-.07,.14,field);
	float whitehot=smoothstep(.24,.65,field)*(.74+.26*tongue);
	vec3 amber=mix(vec3(.54,.075,.013),vec3(1.32,.46,.071),smoothstep(.02,.32,field));
	ALBEDO=mix(amber,vec3(1.6,.85,.31),whitehot);
	ALPHA=body*edge*heat*smoothstep(.0,.055,p.y);
}
