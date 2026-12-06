shader_type spatial;
render_mode cull_disabled;
uniform sampler2D linen: source_color,repeat_enable,filter_linear_mipmap;
uniform float pressure=0.;
void vertex(){
	float u=UV.x;
	float bend=mix(.79,.12,pressure);
	VERTEX.x-=u*u*bend*.61;
	VERTEX.y-=u*u*bend;
	VERTEX.y+=sin(TIME*4.5-u*5.)*.075*u;
	VERTEX.z+=sin(TIME*3.5-u*5.5)*(.071+.085*pressure)*u;
}
void fragment(){
	float stripes=step(.54,fract(UV.x*2.8+.11));
	float hem=1.-smoothstep(.014,.038,min(UV.x,1.-UV.x));
	float fiber=texture(linen,UV*vec2(2.2,1.3)).r;
	vec3 cloth=mix(vec3(.54,.212,.105),vec3(.89,.75,.49),stripes);
	ALBEDO=mix(cloth,vec3(.25,.37,.31),hem)*(.79+fiber*.42);
	ROUGHNESS=.95;
}
