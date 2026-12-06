shader_type spatial;
render_mode diffuse_burley;

uniform sampler2D linen:source_color,repeat_enable,filter_linear_mipmap_anisotropic;
float stroke(vec2 p,vec2 a,vec2 b,float width){
	vec2 v=b-a;
	float d=length(p-a-v*clamp(dot(p-a,v)/dot(v,v),0.,1.));
	return 1.-smoothstep(width,width+max(.001,fwidth(d)),d);
}
void fragment(){
	float weave=texture(linen,UV*vec2(2.5,1.15)).r;
	float shoulder=.198+.048*cos(UV.x*12.566);
	float seam=abs(UV.y-shoulder);
	vec3 wool=mix(vec3(.020,.142,.138),vec3(.035,.222,.198),weave);
	wool=mix(wool,vec3(.039,.086,.112)*(.87+.35*weave),1.-smoothstep(shoulder-.006,shoulder+.006,UV.y));
	wool=mix(wool,vec3(.58,.38,.15),1.-smoothstep(.002,.008,seam));
	// The courier service uses a pair of swept feathers below the back yoke.
	vec2 p=vec2(abs(UV.x-.422),UV.y);
	float feather=stroke(p,vec2(0.,.384),vec2(.058,.289),.006);
	feather=max(feather,stroke(p,vec2(.011,.396),vec2(.055,.334),.004));
	wool=mix(wool,vec3(.75,.57,.30),feather*.92);
	ALBEDO=wool;
	ROUGHNESS=.86;
	SPECULAR=.19;
}
