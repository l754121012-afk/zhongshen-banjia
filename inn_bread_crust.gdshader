shader_type spatial;
render_mode cull_disabled;
uniform vec4 baked_gold:source_color=vec4(.75,.42,.17,1.);
uniform vec4 split_crust:source_color=vec4(.91,.71,.45,1.);
uniform vec4 crumb:source_color=vec4(.90,.77,.56,1.);
uniform float dipped=0.0;
varying vec3 loaf;
varying vec2 tear;
float hash(vec3 p) {
	p=fract(p*.1031); p+=dot(p,p.zyx+31.32);
	return fract((p.x+p.y)*p.z);
}
float noise3(vec3 p) {
	vec3 i=floor(p),v=fract(p); v=v*v*(3.-2.*v);
	return mix(mix(mix(hash(i),hash(i+vec3(1,0,0)),v.x),mix(hash(i+vec3(0,1,0)),hash(i+vec3(1,1,0)),v.x),v.y),
		mix(mix(hash(i+vec3(0,0,1)),hash(i+vec3(1,0,1)),v.x),mix(hash(i+vec3(0,1,1)),hash(i+vec3(1,1,1)),v.x),v.y),v.z);
}
void vertex(){loaf=VERTEX;tear=UV2;}
void fragment() {
	float bloom=noise3(loaf*vec3(19.,26.,21.));
	float mottling=noise3(loaf*49.);
	float grain=noise3(loaf*195.);
	float dorsal=smoothstep(.122,.196,loaf.y);
	float nick=abs(fract(loaf.x*7.6-loaf.z*2.85+.5)-.5);
	float incision=(1.-smoothstep(.065,.135,nick)) * dorsal;
	float ear=(1.-smoothstep(.015,.065,abs(nick-.15))) * dorsal;
	vec3 crust=baked_gold.rgb*mix(.74,1.21,bloom)*(.91+.15*mottling);
	crust*=1.-ear*.24;
	crust=mix(crust,split_crust.rgb*(.83+.22*grain),incision*.94);
	float dust=smoothstep(.38,.79,bloom*.64+grain*.36)*(.18+.60*dorsal);
	crust=mix(crust,vec3(.68,.50,.32),dust*.29);
	float pores=smoothstep(.66,.80,mottling)+.4*smoothstep(.72,.9,grain);
	vec3 flesh=crumb.rgb*(.92+.13*bloom)*(1.-.44*min(1.,pores));
	flesh=mix(flesh,crust,smoothstep(.82,.98,tear.x));
	ALBEDO=mix(crust,flesh,tear.y);
	ROUGHNESS=mix(.79,.96,tear.y);
	float soaked=dipped*(1.-smoothstep(.037+.016*mottling,.057+.022*mottling,loaf.y));
	ALBEDO=mix(ALBEDO,ALBEDO*vec3(.84,.38,.19),soaked*.82);
	ROUGHNESS=mix(ROUGHNESS,.39,soaked);
	SPECULAR=.20+.17*soaked;
}
