shader_type spatial;
render_mode cull_disabled;
#include "res://quarry_limestone.gdshaderinc"
uniform sampler2D aggregate : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D cliff_scan : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 base:source_color=vec4(.71,.61,.49,1.);
uniform vec4 mortar:source_color=vec4(.52,.46,.39,1.);
uniform bool show_courses=true;
uniform float water_elevation=-1000.;
varying vec3 pt;
varying vec3 face;
varying float quarry_tone;
void vertex(){
	quarry_tone=COLOR.r;
	pt=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
float block_seed(vec2 cell){return fract(sin(dot(cell,vec2(65.74,17.32)))*8758.23);}
void fragment(){
	vec3 stone=quarry_section(aggregate,pt,face,.64);
	float wet=1.-smoothstep(water_elevation-.06,water_elevation+.52,pt.y+stone.x*.18);
	vec3 block=quarry_limestone(base.rgb,stone,face.y,wet);
	if(show_courses){
		vec2 uv=quarry_face_uv(pt,face)/vec2(1.06,.44);
		float row=floor(uv.y);
		uv.x+=.5*mod(row,2.)+.25*block_seed(vec2(row,2.));
		vec2 edges=.5-abs(fract(uv)-.5);
		float dist=min(edges.x*1.06,edges.y*.44)+(stone.y-.5)*.015;
		float aa=clamp(fwidth(dist),.001,.045);
		float joint=smoothstep(.008-aa,.029+aa,dist);
		float bevel=(1.-smoothstep(.021,.061+aa,dist))*joint;
		block*=.84+.24*block_seed(floor(uv));
		block=mix(mortar.rgb*(.76-.25*wet),block*(1.+.18*bevel),joint);
	}
	vec3 scan=texture(cliff_scan,quarry_face_uv(pt,face)*.54).rgb;
	ALBEDO=quarry_scan_color(block*(.49+.51*quarry_tone),scan,.49);
	NORMAL=quarry_scan_normal(VERTEX,NORMAL,.024*scan.r);
	ROUGHNESS=mix(.90,.63,wet);
}
