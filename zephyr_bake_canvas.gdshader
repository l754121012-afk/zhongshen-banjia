shader_type spatial;
render_mode cull_disabled,diffuse_burley;
uniform sampler2D weave:source_color,repeat_enable,filter_linear_mipmap;
uniform vec4 teal:source_color=vec4(.19,.43,.44,1.);
uniform vec4 oat:source_color=vec4(.81,.72,.51,1.);
uniform vec4 red:source_color=vec4(.62,.35,.23,1.);
varying vec2 cloth;
void vertex(){
	cloth=UV;
	float free_edge=smoothstep(.18,.97,UV.x);
	VERTEX.y+=free_edge*(.023*sin(TIME*2.75+UV.y*12.)+.018*sin(TIME*3.9+UV.y*6.));
}
void fragment(){
	float along=cloth.x;
	float end_band = smoothstep(.74,.755,along)-smoothstep(.91,.92,along);
	float pinstripe = smoothstep(.683,.689,along)-smoothstep(.70,.711,along);
	float pattern=1.-smoothstep(.13,.23,abs(fract(cloth.y*8.)-.50)*1.03+abs(along-.83)*5.6);
	float fiber=texture(weave,cloth*vec2(2.,5.)).r;
	float stripe=smoothstep(.29,.33,fract(cloth.y*6.))*(1.-smoothstep(.57,.61,fract(cloth.y*6.)));
	vec3 linen=mix(oat.rgb*vec3(.94,.91,.84),teal.rgb,.68*stripe);
	vec3 dye=mix(linen,teal.rgb,clamp(end_band+pinstripe,0.,1.));
	dye=mix(dye,red.rgb,pattern);
	float pleat=.91+.085*cos(cloth.y*12.*3.14159+.46*sin(along*5.));
	ALBEDO=dye*(.81+.32*fiber)*pleat;
	ROUGHNESS=.89;SPECULAR=.19;BACKLIGHT=dye*.19;
}