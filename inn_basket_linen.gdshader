shader_type spatial;
render_mode cull_disabled;
void fragment(){
	float stripe=min(abs(UV.y-.777),abs(UV.y-.887));
	float band=(1.-smoothstep(.012,.021,stripe));
	float weft=.5+.5*sin(UV.y*344.)*sin(UV.x*448.);
	float weave=mix(weft,.5,smoothstep(.01,.06,fwidth(UV.y)));
	ALBEDO=mix(vec3(.66,.51,.30),vec3(.075,.22,.235),band)*(.92+.12*weave);
	ROUGHNESS=.97;
}
