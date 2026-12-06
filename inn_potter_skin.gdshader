shader_type spatial;
render_mode diffuse_burley;
uniform bool face = false;
uniform float profile = 0.;
uniform float weathering = 0.;
uniform vec4 pigment : source_color = vec4(.84,.61,.43,1.);
varying vec3 sculpture;
float hill(vec2 p,vec2 center,vec2 width){
	vec2 d=(p-center)/width;
	return exp(-dot(d,d));
}
float features(vec2 p){
	float bridge=.072*hill(p,vec2(0.,.008),vec2(.059,.160));
	float tip=.106*hill(p,vec2(0.,-.070),vec2(.073,.058));
	float wings=.035*hill(vec2(abs(p.x),p.y),vec2(.077,-.082),vec2(.033,.038));
	float cheeks=.031*hill(vec2(abs(p.x),p.y),vec2(.26,-.044),vec2(.12,.09));
	return bridge*(1.+.44*profile)+tip*(1.+.19*profile)+wings*(1.+.27*profile)+cheeks*(1.-.35*profile);
}
void vertex(){
	sculpture=VERTEX;
	if(face && VERTEX.z>.06 && abs(VERTEX.x)<.495){
		float fade=smoothstep(.06,.23,VERTEX.z);
		float chin=1.-smoothstep(-.42,-.10,VERTEX.y);
		VERTEX.x*=1.+profile*.13*chin;
		float relief=features(VERTEX.xy);
		vec2 slope=vec2(features(VERTEX.xy+vec2(.001,0.))-relief,features(VERTEX.xy+vec2(0.,.001))-relief)*1000.;
		VERTEX.z+=relief*fade;
		NORMAL=normalize(vec3(NORMAL.xy-slope*NORMAL.z*fade,NORMAL.z));
	}
}
void fragment(){
	vec3 p=sculpture;
	float warm=0.;
	float form=.93;
	if(face){
		float cheek=exp(-dot((vec2(abs(p.x)-.287,p.y+.035))*vec2(6.,7.8),(vec2(abs(p.x)-.287,p.y+.035))*vec2(6.,7.8)));
		float socket=exp(-dot(vec2(abs(p.x)-.194,p.y-.103)*vec2(8.,12.),vec2(abs(p.x)-.194,p.y-.103)*vec2(8.,12.)));
		float front=smoothstep(.08,.34,p.z);
		warm=(cheek*.55+.19*hill(p.xy,vec2(0.,-.07),vec2(.09,.062)))*front;
		form=.72+.25*smoothstep(-.52,.21,p.y)+.14*smoothstep(-.5,.46,p.x)-.14*socket*front;
		form-=.12*smoothstep(.21,.43,p.y)*front;
		float crease=p.y+.027+.86*(abs(p.x)-.101);
		form-=max(profile,0.)*.15*exp(-crease*crease*4200.)*smoothstep(.066,.15,abs(p.x))*(1.-smoothstep(.19,.27,abs(p.x)))*front;
		vec2 malar=vec2(abs(p.x)-.285,p.y+.004)*vec2(7.0,12.0);
		form+=.19*exp(-dot(malar,malar))*front;
		form+=.10*smoothstep(-.15,.45,p.z)*smoothstep(-.20,.19,p.y);
	}
	ALBEDO=pigment.rgb*mix(vec3(1.),vec3(1.12,.63,.58),warm)*form;
	if(face && profile>.5){
		float front=smoothstep(.11,.35,p.z);
		float jawline=-.267+.255*smoothstep(.06,.38,abs(p.x));
		float stubble=(1.-smoothstep(jawline-.085,jawline+.055,p.y))*front;
		float whisker=.5+.5*sin(140.*p.x+2.1*sin(46.*p.y))*cos(113.*p.y+3.1*p.x);
		ALBEDO=mix(ALBEDO,vec3(.12,.085,.062)*form,stubble*(.32+.17*whisker));
		float crow=abs(p.x)-.262;
		float eye_line=p.y-.088+crow*.23;
		ALBEDO*=1.-.095*exp(-eye_line*eye_line*17000.)*smoothstep(.003,.049,crow)*(1.-smoothstep(.064,.118,crow))*front;
		if(weathering>.0){
			float brow=p.y-.233-.029*cos(p.x*10.);
			float line=exp(-brow*brow*16500.)+.66*exp(-pow(brow-.060,2.)*17000.);
			float forehead=(1.-smoothstep(.18,.34,abs(p.x)))*front;
			float under=p.y-.045-.18*(abs(p.x)-.19);
			float lid=exp(-under*under*20000.)*smoothstep(.085,.14,abs(p.x))*(1.-smoothstep(.24,.30,abs(p.x)));
			ALBEDO*=1.-weathering*(.15*line*forehead+.18*lid*front);
		}
	}
	ROUGHNESS=.72;
	SPECULAR=.27;
	// Thin skin picks up a warm rim on the ears and cheeks at a grazing angle.
	float edge=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
	float thin=smoothstep(.26,.47,abs(p.x));
	ALBEDO+=pigment.rgb*vec3(.095,.028,.014)*edge*thin;
}
