shader_type sky;
uniform sampler2D cloud_field : repeat_enable,filter_linear_mipmap;
uniform vec4 air_tint : source_color=vec4(.7,.77,.8,1.);
uniform float air_mix=.15;
void sky(){
	vec3 dir=EYEDIR;
	float up=max(dir.y,0.);
	vec3 horizon=vec3(.71,.75,.72);
	vec3 sky_color=mix(horizon,vec3(.22,.44,.59),smoothstep(.0,.68,up));
	vec2 uv=dir.xz/max(.09,up+.12);
	float banks=texture(cloud_field,uv*.082).g*.62+texture(cloud_field,uv*.21+vec2(.3,.6)).r*.38;
	float clouds=smoothstep(.43,.65,banks)*smoothstep(.025,.14,up);
	sky_color=mix(sky_color,mix(vec3(.69,.73,.75),vec3(.94,.886,.76),smoothstep(.49,.67,banks)),clouds*.78);
	COLOR=mix(sky_color,air_tint.rgb,air_mix*(1.-smoothstep(.02,.62,up)));
}
