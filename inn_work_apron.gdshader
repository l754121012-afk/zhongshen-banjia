shader_type spatial;
render_mode cull_disabled;
uniform sampler2D linen : source_color, repeat_enable,filter_linear_mipmap;
void vertex(){
	float drape=(1.-smoothstep(.06,.52,UV.y))*sin(UV.x*9.3-1.);
	VERTEX.z+=.009*sin(TIME*2.1+UV.x*2.5)*drape;
}
float seam(float x,float radius){return 1.-smoothstep(radius,radius+max(fwidth(x),.0017),abs(x));}
void fragment(){
	vec2 uv=UV*vec2(3.2,3.9);
	float flax=texture(linen,uv).r;
	float coarse=texture(linen,UV*vec2(.79,1.1)+vec2(.42,.31)).r;
	float wale=.5+.5*cos(UV.x*36.+UV.y*2.);
	vec3 twill=mix(vec3(.042,.099,.116),vec3(.099,.190,.197),.35+.22*wale+.25*flax);
	float clay=exp(-dot((UV-vec2(.23,.37))*vec2(4.,6.),(UV-vec2(.23,.37))*vec2(4.,6.)))*smoothstep(.29,.77,.49*flax+.51*coarse);
	float band=seam(UV.y-.085,.021)+seam(UV.y-.132,.004);
	float selv=seam(abs(UV.x-.50)-.455,.005)*smoothstep(.12,.54,fract(UV.y*52.));
	float chest=seam(abs(UV.x-.50)-.37,.006)*smoothstep(.56,.64,UV.y)*smoothstep(.02,.27,fract(UV.y*35.));
	twill=mix(twill,vec3(.47,.28,.115),clamp(.77*band+.81*selv+.70*chest,0.,1.));
	ALBEDO=mix(twill,vec3(.32,.182,.107),clay*.65);
	ROUGHNESS=.89;
	SPECULAR=.24;
}
