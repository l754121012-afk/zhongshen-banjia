shader_type spatial;
render_mode cull_disabled;
#include "res://quarry_limestone.gdshaderinc"
uniform sampler2D aggregate : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D cliff_scan : repeat_enable, filter_linear_mipmap_anisotropic;
uniform bool fault=false;
varying vec3 world;
varying vec3 surface_axis;
varying float facet_tone;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	surface_axis=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	facet_tone=COLOR.r;
}
void fragment(){
	vec2 face_uv=quarry_face_uv(world,surface_axis);
	vec3 casts=texture(aggregate,face_uv*.054+vec2(.34,.74)).rgb;
	vec2 scanned_uv=vec2(face_uv.x*.146, face_uv.y*.195+face_uv.x*.022)+vec2(.13,.35);
	vec3 scan=texture(cliff_scan,scanned_uv+casts.rg*.038).rgb;
	float pores=texture(aggregate,face_uv*.96).g;
	float folded=(world.y+world.x*.13-world.z*.21)*.54+.69*casts.r;
	float beds=sin(folded*3.31+.49*sin(folded*1.47))*.5+.5;
	float iron=smoothstep(.35,.77,.34*casts.r+.21*beds+.45*scan.b);
	vec3 chalk=mix(vec3(.196,.207,.198),vec3(.357,.309,.233),iron);
	float crack=abs(fract(folded*.67+.18*casts.g)-.5);
	float fissure=(1.-smoothstep(.012,.041+fwidth(folded),crack))*smoothstep(.28,.64,casts.b);
	float wall=1.-smoothstep(.36,.82,abs(surface_axis.y));
	// Steep cracks terminate at a bedding plane. This breaks long courses
	// into individual wedges, with clay washed down the scale of a rock face.
	float course=floor((world.y+world.x*.12)/3.65);
	float joint=world.x*.237+world.y*.115+sin(course*7.3)*1.6+.11*casts.b;
	float fracture=abs(fract(joint)-.5)*4.2;
	float chipped=1.-smoothstep(.018,.052+min(.055,fwidth(fracture)),fracture);
	float runnel=(1.-smoothstep(.06,.46,fracture))*(.41+.59*casts.g);
	chalk=mix(chalk,vec3(.167,.148,.109),.38*wall*runnel);
	float exposed=smoothstep(.46,.87,surface_axis.y);
	chalk=mix(chalk,vec3(.424,.391,.313),exposed*.62+.14*smoothstep(.74,.98,beds));
	float oxide=smoothstep(.48,.82,scan.b)*(.44+.56*casts.r);
	chalk=mix(chalk,chalk*vec3(1.08,.93,.76),oxide*.53);
	chalk*=.58+.32*scan.g+.25*scan.b;
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 u=cross(dy,NORMAL),v=cross(NORMAL,dx);
	float det=dot(dx,u);
	float height=scan.r*(.19-.09*smoothstep(28.,96.,length(VERTEX)));
	NORMAL=normalize(max(abs(det),.0000001)*NORMAL-sign(det)*(dFdx(height)*u+dFdy(height)*v));
	ALBEDO=chalk*(.81+.24*pores+.1*casts.b)*(.70+.30*facet_tone)*(1.-fissure*.33)*(1.-.42*wall*chipped);
	float sunward=clamp(.55+.33*surface_axis.z-.26*surface_axis.x,.16,1.);
	ALBEDO=mix(ALBEDO,vec3(.56,.42,.29)*(.88+.12*scan.g),.29+.15*sunward);
	float sky=.45+.55*clamp(surface_axis.y+.43,0.,1.);
	EMISSION=ALBEDO*vec3(.17,.18,.21)+vec3(.064,.077,.115)*sky;
	if(fault){
		// Strong tilted joints interrupt the horizontal limestone courses.
		vec2 face=vec2(world.x+.36*world.z,world.y);
		float weather=texture(aggregate,face*.039).r;
		float panel=fract(face.x*.077-face.y*.035+.14*sin(face.y*.084)+.09*weather);
		float vein=1.-smoothstep(.007,.042,min(panel,1.-panel));
		float sun=clamp(.53+.46*surface_axis.x+.31*surface_axis.z,.05,1.);
		vec3 mineral=mix(vec3(.29,.265,.265),vec3(.59,.49,.37),sun);
		ALBEDO=mix(ALBEDO,mineral*(.80+.26*weather)*(1.-.47*vein),.76);
		EMISSION=ALBEDO*vec3(.24,.255,.29)+vec3(.028,.034,.043);
	}
	ROUGHNESS=.92;
	SPECULAR=.14;
}
