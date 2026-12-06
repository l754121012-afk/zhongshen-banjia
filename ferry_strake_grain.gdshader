shader_type spatial;
render_mode cull_disabled;
varying vec3 craft;
void vertex(){craft=VERTEX;}
void fragment(){
	vec3 pigment=pow(COLOR.rgb,vec3(1.85));
	float ring=craft.y*39.+craft.z*3.7+.66*sin(craft.x*2.+craft.z*1.4)+.46*sin(craft.x*3.4+craft.y*5.);
	float grain=sin(ring)*.048+sin(ring*2.31+craft.x)*.021;
	float wet=1.-smoothstep(-.49,.0,craft.y);
	ALBEDO=pigment*(.95+grain-.16*wet);
	ROUGHNESS=mix(.55,.28,wet);
	SPECULAR=.27+wet*.14;
}
