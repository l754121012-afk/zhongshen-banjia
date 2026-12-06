shader_type spatial;
render_mode cull_disabled;
#include "res://quarry_limestone.gdshaderinc"

uniform sampler2D aggregate : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D cliff_scan : repeat_enable, filter_linear_mipmap_anisotropic;
uniform bool coping = false;
varying vec3 position_m;
varying vec3 face;
varying float fatigue;

void vertex(){
	position_m=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	fatigue=COLOR.r;
}

vec2 site_seed(vec2 cell){
	return fract(sin(vec2(dot(cell,vec2(37.17,91.31)),dot(cell,vec2(17.47,71.93))))*4375.52);
}

void fragment(){
	vec2 face_uv=quarry_face_uv(position_m,face);
	vec3 grain=texture(aggregate,face_uv*.78+vec2(.19,.74)).rgb;
	vec3 quarry=texture(cliff_scan, face_uv*.29+vec2(.47,.82)).rgb;
	float age=texture(aggregate,position_m.xz*.085+vec2(.61,.15)).b;
	vec3 marl=mix(vec3(.237,.202,.149),vec3(.398,.351,.269),age*.32+grain.r*.30+quarry.b*.38);
	if(!coping){
		// Dry limestone rubble is flattish under compression. A warped cell
		// boundary gives each stone its own sloping shoulders and deep joint.
		vec2 uv=face_uv/vec2(.94,.41);
		uv.x+=uv.y*.19;
		uv+=vec2(grain.g-.5,grain.b-.5)*.046;
		vec2 cell=floor(uv);
		float nearest=8., next=8.;
		vec2 key=cell;
		for(int iy=-1;iy<=1;iy++){
			for(int ix=-1;ix<=1;ix++){
				vec2 id=cell+vec2(float(ix),float(iy));
				vec2 anchor=id+.18+.64*site_seed(id);
				float dst=length(anchor-uv);
				if(dst<nearest){next=nearest;nearest=dst;key=id;}
				else if(dst<next){next=dst;}
			}
		}
		float gap=(next-nearest)*.45;
		float aa=min(.09,fwidth(gap));
		float stone=smoothstep(.016-aa,.048+aa,gap);
		float rim=stone*(1.-smoothstep(.05,.13+aa,gap));
		marl*=.78+.40*site_seed(key+9.).y;
		vec3 earth=mix(vec3(.075,.077,.054),vec3(.139,.117,.080),grain.g);
		marl=mix(earth,marl*(1.+rim*.13),stone);
	}else{
		float lichen=smoothstep(.54,.72,.60*age+.40*grain.r)*smoothstep(.20,.72,face.y);
		marl=mix(marl,vec3(.240,.257,.156),lichen*.60);
		marl*=.83+.24*fatigue;
	}
	ALBEDO=marl*(.74+.13*grain.g+.18*quarry.g+.09*quarry.b);
	ROUGHNESS=.97;
	SPECULAR=.12;
}
