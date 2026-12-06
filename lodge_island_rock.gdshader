shader_type spatial;
render_mode cull_disabled;
#include "res://quarry_limestone.gdshaderinc"
varying vec3 world_metres;
uniform sampler2D aggregate : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D relief_map : repeat_disable, filter_linear;
uniform vec4 limestone : source_color = vec4(.89,.79,.62,1.);
uniform vec4 shadow_bed : source_color = vec4(.49,.46,.40,1.);
uniform vec4 scrub : source_color = vec4(.37,.49,.30,1.);
uniform vec4 pasture : source_color = vec4(.55,.62,.37,1.);
varying vec3 point;
varying vec3 axis;
varying vec3 bed;
void vertex(){world_metres=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;point=VERTEX;axis=NORMAL;bed=COLOR.rgb;}
float relief_height(vec2 position){
	return textureLod(relief_map,(position+vec2(48.,24.))/vec2(96.,48.),0.).r*26.-2.;
}
void fragment(){
	vec3 n=abs(normalize(axis));
	vec2 uv=n.y>.67?point.xz:(n.x>n.z?point.zy:point.xy);
	float grains=texture(aggregate,uv*.42).g;
	float patch=texture(aggregate,point.xz*.045+vec2(.39,.23)).r;
	float joint=point.y*.25+point.x*.025+.29*sin(point.z*.17)+.24*sin(point.x*.14+point.y*.23)+.30*patch;
	float strata=.5+.5*cos(joint*6.2832+.50*sin(point.x*.39));
	float plane=texture(aggregate,uv*.12+vec2(.33,.72)).r;
	float bedding=smoothstep(.16,.59,strata+.34*(plane-.5));
	// In the cliff the cleaner joint is exposed; on the weathered back
	// it disappears beneath irregular patches of lichen and gravel.
	float exposure=mix(.88,.21+.34*smoothstep(.35,.64,plane),bed.g);
	float vein=mix(.47,bedding,exposure);
	vec3 stone=mix(shadow_bed.rgb,limestone.rgb,.13+.32*vein+.30*grains+.23*plane);
	stone*=mix(.94,1.,smoothstep(.02,.21,abs(fract(joint)-.5)));
	float shelf_mask=smoothstep(.48,.76,n.y+(patch-.5)*.28);
	float cover=shelf_mask*smoothstep(.85,3.,point.y);
	vec3 turf=mix(scrub.rgb,pasture.rgb,smoothstep(.24,.73,patch))*(.82+.31*grains);
	cover*=bed.g;
	float slip=sin(point.y*.74+point.x*.19)*.073+.038*sin(point.y*2.2);
	float split=abs(fract(point.x*.19+point.y*.07+plane*.23+slip)-.50);
	float seam=1.-smoothstep(.016,.054,split);
	stone*=1.-.38*seam*(1.-bed.g)*smoothstep(.25,.63,plane);
	vec3 block=quarry_section(aggregate,world_metres,axis,1.25);
	stone=quarry_limestone(stone,block,axis.y,1.-smoothstep(.07,1.24,point.y));
	vec3 dye=mix(stone,turf,cover*.92);
	dye*=bed.r;
	// Light reflected from the bay is cooler inside a cleft. Sample the
	// actual mesh heights on either side before applying the fill.
	float ledge=relief_height(point.xz)-point.y;
	float west=relief_height(point.xz+vec2(-2.5,-.6))-point.y-1.2;
	float east=relief_height(point.xz+vec2(2.2,.8))-point.y-1.2;
	float bank=relief_height(point.xz+vec2(.4,-2.4))-point.y-1.1;
	float cavity=smoothstep(.55,3.85,max(ledge,max(min(east,west),bank*.64)));
	dye*=mix(vec3(1.),vec3(.54,.64,.71),cavity*.82);
	ALBEDO=mix(dye*vec3(.65,.77,.79),dye,smoothstep(.1,1.25,point.y));
	// Diffuse sky and shore bounce keeps the sheltered face legible across the bay.
	vec3 local_normal=normalize(axis);
	float relief=clamp(dot(local_normal,normalize(vec3(-.67,.71,.24))),0.,1.);
	EMISSION=dye*(.105+.425*relief)*(1.-.48*cavity)*mix(vec3(1.,.94,.84),vec3(.93,1.,.89),cover);
	ROUGHNESS=mix(.70,.96,smoothstep(.0,1.5,point.y));
}
