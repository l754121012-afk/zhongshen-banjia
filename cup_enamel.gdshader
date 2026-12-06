shader_type spatial;
render_mode cull_disabled;
uniform vec4 glaze : source_color = vec4(.77,.82,.77,1.);
uniform vec4 indigo : source_color = vec4(.16,.34,.40,1.);
uniform vec4 iron : source_color = vec4(.29,.24,.19,1.);
void fragment(){
	float a=UV.x*6.283185;
	float lip=smoothstep(.104,.113,UV.y);
	float stripe=1.-smoothstep(.002,.005+fwidth(UV.y),abs(UV.y-.059));
	float wear=smoothstep(.68,.87,cos(a-2.39)+.09*sin(a*31.))*smoothstep(.099,.119,UV.y);
	float stain=(.5+.5*sin(a*5.+1.6*sin(a*2.+UV.y*18.)))*.12;
	vec3 color=mix(glaze.rgb,glaze.rgb*.72,stain);
	color=mix(color,indigo.rgb,max(lip,stripe));
	ALBEDO=mix(color,iron.rgb,wear);
	ROUGHNESS=mix(.33,.68,wear);
	METALLIC=.12+.56*wear;
}
