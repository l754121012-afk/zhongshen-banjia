shader_type spatial;
render_mode cull_disabled,diffuse_burley;
uniform sampler2D flax:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
uniform vec4 dye:source_color=vec4(.49,.28,.21,1.);
uniform vec4 hem:source_color=vec4(.77,.57,.36,1.);
uniform float hem_height=.085;
uniform float hem_width=.008;
instance uniform float shoulder_pull=0.;
void vertex(){
	float edge=pow(1.-UV.y,1.45);
	VERTEX.x+=shoulder_pull*.041*edge;
	VERTEX.y+=shoulder_pull*.031*edge*sin(UV.x*6.283);
	VERTEX.z+=shoulder_pull*(.076+.026*sin(UV.x*12.57))*edge;
}
void fragment(){
	vec2 grain=UV*vec2(7.,2.5);
	float fibre=texture(flax,grain).r;
	float x=texture(flax,grain+vec2(.008,0.)).r-fibre;
	float y=texture(flax,grain+vec2(0.,.008)).r-fibre;
	float weave=.85+.40*fibre;
	float edge=max(fwidth(UV.y),.002);
	float line=1.-smoothstep(hem_width,hem_width+edge,abs(UV.y-hem_height));
	float thread=(1.-smoothstep(.0015,.0015+edge,abs(UV.y-hem_height-.031)))*smoothstep(.07,.29,fract(UV.x*108.))*(1.-smoothstep(.74,.94,fract(UV.x*108.)));
	ALBEDO=mix(dye.rgb*weave,hem.rgb*weave,.73*line+.67*thread);
	NORMAL_MAP=normalize(vec3(-x*.59,-y*.59,1.))*.5+.5;
	ROUGHNESS=.89;
	SPECULAR=.22;
}
