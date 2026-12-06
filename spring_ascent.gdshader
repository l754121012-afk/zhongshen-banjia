shader_type spatial;
render_mode cull_disabled, depth_prepass_alpha;

instance uniform float reach : hint_range(0.,1.)=0.;
instance uniform vec3 mouth_shift=vec3(0.);
uniform bool falling=false;
uniform bool poured=false;
instance uniform vec3 pour_to=vec3(0.,-1.,.3);
instance uniform vec4 pour_crest=vec4(0.);
vec3 pour_path(float t){
	if(pour_crest.w>.5){
		vec3 edge=pour_crest.xyz;
		if(t<.6){
			float u=t/.6;
			return edge*u+vec3(0.,.18*sin(3.14159*u),0.);
		}
		float v=(t-.6)/.4;
		return edge+(pour_to-edge)*vec3(v,v*v,v);
	}
	return pour_to*vec3(t,t*t,t);
}
void vertex(){
	float t=UV.y;
	float wave=sin(t*19.-TIME*9.+UV.x*4.);
	if(poured){
		vec3 tangent=normalize(pour_path(t+.003)-pour_path(t-.003));
		vec3 side=normalize(cross(tangent,abs(tangent.z)>.94?vec3(1.,0.,0.):vec3(0.,0.,1.)));
		vec3 outward=side*cos(UV.x*6.28318)+cross(tangent,side)*sin(UV.x*6.28318);
		float radius=mix(.068,.036,t)+.006*wave*sin(3.14159*t);
		VERTEX=pour_path(t)+outward*radius;
		NORMAL=outward;
	}else if(falling){
		VERTEX.z+=t*(.026*wave+.015*sin(t*29.-TIME*13.));
	}else{
		VERTEX+=mouth_shift*(1.-smoothstep(0.,.4,t));
		VERTEX+=NORMAL*sin(PI*t)*(.012*wave+.008*sin(t*29.-TIME*12.));
	}
}
void fragment(){
	float t=UV.y;
	float crossway=falling?UV.x:UV.x*2.;
	float sweep=sin(t*14.-TIME*7.+crossway*3.);
	float braid=sin(crossway*17.+1.7*sweep+.7*sin(t*28.-TIME*11.));
	float drop=.5+.5*sin(t*37.-TIME*15.+crossway*5.+sweep);
	if(!falling && t>reach+.024*(drop-.5)){discard;}
	if(falling){
		float edge=.04+.026*sin(t*33.-TIME*10.)+.016*sweep;
		if(min(UV.x,1.-UV.x)<edge || t>.977+.019*braid){discard;}
	}
	float bands=smoothstep(.66,.98,braid);
	float foam=bands*smoothstep(.32,.89,drop);
	float fresnel=pow(1.-abs(dot(normalize(NORMAL),normalize(VIEW))),2.);
	vec3 clear=vec3(.11,.35,.34);
	vec3 white=vec3(.75,.87,.77);
	ALBEDO=mix(clear,white,clamp(foam+.20*fresnel,0.,1.));
	EMISSION=mix(vec3(.016,.058,.052),vec3(.47,.59,.51),foam);
	ROUGHNESS=.22+.22*foam;
	SPECULAR=.5;
	ALPHA=clamp(.28+.25*fresnel+.32*foam+.12*drop,.22,.94);
}
