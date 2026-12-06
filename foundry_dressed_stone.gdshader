shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
varying float stone;
uniform vec4 ochre:source_color=vec4(.68,.58,.46,1.);
uniform vec4 lime:source_color=vec4(.83,.75,.62,1.);
uniform vec4 damp:source_color=vec4(.41,.43,.33,1.);
varying vec3 world;
varying vec3 face;
uniform sampler2D aggregate : repeat_enable, filter_linear_mipmap_anisotropic;
#include "res://quarry_limestone.gdshaderinc"
void vertex(){
	p=VERTEX;stone=COLOR.r;
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	vec3 section=quarry_section(aggregate,world,face,.68);
	float foot=1.-smoothstep(.04,.75,p.y+section.x*.25);
	float cap=smoothstep(2.08,2.17,p.y);
	vec3 dressed=mix(ochre.rgb,lime.rgb,clamp((stone-.77)*2.55+.12*section.x+cap*.31,0.,1.));
	dressed=mix(dressed,damp.rgb,foot*.74);
	ALBEDO=quarry_limestone(dressed,section,face.y,foot*.52);
	ROUGHNESS=mix(.94,.71,foot);
}
