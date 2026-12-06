shader_type spatial;
render_mode cull_disabled;
uniform int flow_kind=0;
uniform float direction=1.;
varying vec3 local;
varying vec3 place;
void vertex(){
	local=VERTEX;
	place=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	if(flow_kind==1){
		VERTEX.z+=.025*sin(TIME*5.-UV.y*12.+UV.x*3.)*UV.y;
	}
}
void fragment(){
	float crest=0.;
	float swells=0.;
	float t=TIME;
	if(flow_kind==1){
		float edge=.035+.027*sin(UV.y*18.-t*5.4)+.016*sin(UV.y*34.-t*7.8);
		float crossflow=sin(UV.x*13.1+1.15*sin(UV.y*9.-t*4.7)+.44*sin(UV.y*18.-t*7.1));
		float tip=.958+.031*crossflow+.017*sin(UV.x*24.+t*6.);
		if(min(UV.x,1.-UV.x)<edge || UV.y>tip){discard;}
		float braid=sin(UV.x*19.+1.72*sin(UV.y*10.-t*5.1)+.76*cos(UV.y*19.-t*7.));
		swells=.5+.5*sin(UV.y*24.-t*9.+.88*braid);
		crest=smoothstep(.40,1.,braid)*(.12+.47*swells)+.49*smoothstep(.77,1.,UV.y);
	}else if(flow_kind==2){
		float sector=(fract((atan(local.z,local.x)-.24)/1.04719755+.5)-.5)*1.04719755;
		float rad=length(local.xz);
		float radius=length(vec2(rad*cos(sector)-1.47,rad*sin(sector)));
		float rings=cos(radius*32.-t*5.6+.14*sin(local.z*11.));
		swells=.5+.5*sin(radius*7.-t*2.);
		crest=smoothstep(.82,.99,rings)*(.035+.52*(1.-smoothstep(.05,.64,radius)));
	}else{
		float along=place.x*direction;
		float crosswise=place.z;
		swells=.5+.5*sin(along*3.-t*3.+1.6*sin(crosswise*4.+along*.81));
		float ripple=sin(along*13.-t*8.+2.1*sin(crosswise*8.-along*1.2));
		crest=smoothstep(.67,.98,ripple)*smoothstep(.39,.87,swells);
	}
	vec3 hue=mix(vec3(.025,.246,.240),vec3(.087,.455,.396),swells*.75);
	ALBEDO=mix(hue,vec3(.63,.86,.71),clamp(crest,0.,1.)*.79);
	ROUGHNESS=mix(.25,.47,crest);
	SPECULAR=.41;
}
