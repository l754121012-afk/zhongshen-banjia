shader_type spatial;
render_mode cull_disabled,diffuse_burley;
uniform float aperture=0.;
uniform float spread=0.;
uniform float attitude=0.;
void fragment(){
	float x=(UV.x-.5)*2./(.84+.12*spread+.045*attitude);
	if(abs(x)>=1.)discard;
	float y=(UV.y-.5)*.190;
	float taper=pow(max(.0,1.-x*x),.72);
	float corners=(.008+.021*attitude)*x*x;
	float upper=corners+(.001+.018*aperture)*taper;
	float lower=corners-(.002+.057*aperture)*taper;
	float upper_hem=upper+(.003+.007*taper)*taper;
	float lower_hem=lower-(.003+.009*taper)*taper;
	if(y>upper_hem||y<lower_hem)discard;
	float edge=max(fwidth(y)*.65,.0005);
	vec3 rim=mix(vec3(.244,.091,.063),vec3(.407,.173,.118),smoothstep(lower_hem,lower,y));
	vec3 cavity=mix(vec3(.048,.015,.021),vec3(.145,.034,.038),1.-smoothstep(lower,upper,y));
	float teeth=smoothstep(.42,.80,aperture)*smoothstep(upper-.013,upper-.004,y)*taper;
	cavity=mix(cavity,vec3(.76,.63,.47),teeth);
	float inside=smoothstep(lower-edge,lower+edge,y)*(1.-smoothstep(upper-edge,upper+edge,y));
	ALBEDO=mix(rim,cavity,inside);
	ROUGHNESS=.76;
	SPECULAR=.22;
}
