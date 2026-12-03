shader_type spatial;
render_mode diffuse_burley;
uniform bool face = false;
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
	return bridge+tip+wings+cheeks;
}
void vertex(){
	sculpture=VERTEX;
	if(face && VERTEX.z>.06 && abs(VERTEX.x)<.495){
		float fade=smoothstep(.06,.23,VERTEX.z);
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
		vec2 malar=vec2(abs(p.x)-.285,p.y+.004)*vec2(7.0,12.0);
		form+=.19*exp(-dot(malar,malar))*front;
		form+=.10*smoothstep(-.15,.45,p.z)*smoothstep(-.20,.19,p.y);
	}
	ALBEDO=pigment.rgb*mix(vec3(1.),vec3(1.12,.63,.58),warm)*form;
	ROUGHNESS=.72;
	SPECULAR=.27;
	SSS_STRENGTH=.13;
}
