shader_type spatial;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap_anisotropic;
uniform bool counter_front=false;
varying vec3 local;
void vertex(){local=VERTEX;}
void fragment(){
	vec2 wood=vec2(local.z*3.99,counter_front?local.y*1.08:local.x*.88);
	float swirl=texture(grain,wood*vec2(.32,.62)).g;
	float fibers=texture(grain,wood*vec2(.72,4.5)+swirl*.027).r;
	vec3 timber=mix(vec3(.151,.088,.055),vec3(.322,.202,.127),.58*fibers+.42*swirl);
	if(counter_front){
		float plank=abs(fract((local.z+.5)*9.)-.5)*2.;
		float seam=smoothstep(.91,.99,plank);
		float rubbed=smoothstep(.25,.83,fibers+.25*swirl+local.y*.15);
		vec3 paint=mix(vec3(.079,.133,.113),vec3(.127,.19,.154),fibers);
		ALBEDO=mix(paint,timber,.48*rubbed)*(1.-.42*seam);
		ROUGHNESS=.88;
	}else{
		vec2 p=vec2(wood.x-.54,wood.y);
		float flour=(1.-smoothstep(.10,.87,length(p*vec2(.80,1.55))))*smoothstep(.28,.64,.63*swirl+.37*fibers);
		float bowl=1.-smoothstep(.014,.042,abs(length(p-vec2(.22,.15))-.238));
		float drag=exp(-56.*abs(p.y+.085+.045*sin(5.1*p.x)))*exp(-3.5*p.x*p.x);
		float top=smoothstep(.40,.49,local.y);
		flour=clamp(flour*.68+bowl*.37-drag*.65,0.,1.)*top;
		ALBEDO=mix(timber*(.84+.16*top),vec3(.52,.432,.319),flour);
		ROUGHNESS=mix(.70,.96,flour);
	}
}
