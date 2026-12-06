shader_type spatial;
render_mode cull_disabled;
uniform float draw=0.;
varying float wet;
void vertex(){
	wet=1.-smoothstep(1.06,2.37,VERTEX.y);
	float slack=wet*wet*(1.-draw);
	VERTEX.z+=slack*(.052+.036*sin(VERTEX.x*2.1+TIME*1.3));
	VERTEX.y-=slack*.065;
}
void fragment(){
	ALBEDO=mix(vec3(.21,.241,.165),vec3(.069,.119,.107),wet);
	ROUGHNESS=mix(.92,.46,wet);
	SPECULAR=.32;
}
