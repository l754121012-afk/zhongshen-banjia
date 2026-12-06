shader_type spatial;
render_mode cull_disabled;
uniform sampler2D scrub : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D rock : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 loc;
varying vec2 ring;
void vertex(){
	loc=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	ring=VERTEX.xz;
}
void fragment(){
	vec3 ground=texture(scrub,loc.xz*.105).rgb;
	float patch=texture(scrub,loc.xz*.031+vec2(.29,.52)).g;
	vec2 axis=normalize(ring+vec2(.001));
	float furrow=length(ring)*2.9+.44*sin(dot(loc.xz,vec2(.13,.09)));
	float line=.5+.5*cos(furrow*6.28318);
	line=mix(line,.5,smoothstep(.13,.55,fwidth(furrow)));
	vec3 turf=COLOR.rgb*(.69+.45*ground.g+.31*patch)*(.91+.16*line);
	float joint=dot(loc.xz,vec2(.15,.25))+loc.y*2.1;
	vec3 mineral=texture(rock,vec2(dot(loc.xz,vec2(-axis.y,axis.x))*.21,loc.y*.38)).rgb;
	vec3 wall=vec3(.223,.203,.158)*(.70+.64*mineral.g)*(.88+.12*smoothstep(.0,.22,abs(fract(joint)-.5)));
	float heath=smoothstep(.32,.61,patch*.64+ground.g*.36);
	vec3 olive_soil=mix(turf*.83,vec3(.120,.158,.090),heath*.60);
	ALBEDO=mix(olive_soil,wall,UV.x*.86);
	ROUGHNESS=.94;
}
