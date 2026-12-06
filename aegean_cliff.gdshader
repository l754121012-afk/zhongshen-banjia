shader_type spatial;
render_mode cull_disabled;
#include "res://quarry_limestone.gdshaderinc"
uniform sampler2D aggregate : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D cliff_scan : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 tint : source_color = vec4(.69,.61,.48,1.);
uniform float bed_height = .81;
uniform float water_elevation = -1000.;
varying vec3 world;
varying vec3 face;
varying float tone;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	tone=COLOR.r;
}
void fragment(){
	vec3 stone=quarry_section(aggregate,world,face,bed_height);
	float wet=1.-smoothstep(water_elevation+.04,water_elevation+.98,world.y+stone.x*.25);
	float ledge=smoothstep(.50,.89,face.y);
	float marl=smoothstep(.20,.78,stone.x+.13*ledge);
	vec3 pigment=tint.rgb*mix(vec3(.69,.75,.76),vec3(1.09,1.05,.94),marl);
	vec2 fault=quarry_face_uv(world,face)*vec2(.245,.32);
	vec3 scan=texture(cliff_scan,fault+vec2(.069,.047)*stone.x).rgb;
	vec3 weathered=quarry_limestone(pigment,stone,face.y,wet)*(.76+.24*tone);
	ALBEDO=quarry_scan_color(weathered,scan,.88);
	NORMAL=quarry_scan_normal(VERTEX,NORMAL,scan.r*.087);
	ROUGHNESS=mix(.93,.62,wet);
}
