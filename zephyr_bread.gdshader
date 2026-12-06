shader_type spatial;
uniform sampler2D crumb:repeat_enable,filter_linear_mipmap;
uniform vec4 base:source_color=vec4(.58,.31,.13,1.);
uniform vec4 top:source_color=vec4(.86,.62,.29,1.);
uniform vec4 flour:source_color=vec4(.91,.82,.62,1.);
varying vec3 loaf;
void vertex(){
	loaf=VERTEX;
	// The dough has a flat hearth side and a hand-shaped asymmetric crown.
	VERTEX.y=max(-.36,VERTEX.y);
	VERTEX.xz*=1.+.042*sin(12.*VERTEX.z+9.*VERTEX.x)+.026*cos(13.*VERTEX.x-3.);
}
void fragment(){
	vec2 surface=loaf.xz+loaf.y*vec2(.12,.53);
	float pores=texture(crumb,surface*5.1).g;
	float meal=texture(crumb,surface*1.3).r;
	float crown=smoothstep(-.28,.33,loaf.y);
	vec3 crust=mix(base.rgb*.70,top.rgb,.72*crown+.18*meal);
	float strip=loaf.x-.43*loaf.z;
	float nick=abs(mod(strip+.103,.221)-.1105);
	float ends=1.-smoothstep(.12,.33,abs(loaf.z)+.25*abs(loaf.x));
	float bloom=(1.-smoothstep(.014,.046,nick))*ends*smoothstep(.17,.36,loaf.y);
	float flouring=smoothstep(.40,.70,pores)*smoothstep(.25,.44,loaf.y)*(1.-bloom);
	crust=mix(crust,flour.rgb,.41*flouring);
	crust=mix(crust,vec3(.58,.368,.15),bloom);
	float lip=1.-smoothstep(.006,.020,abs(nick-.036));
	ALBEDO=crust*(.83+.34*pores)*(1.-.26*ends*lip*crown);
	ROUGHNESS=.78+.18*pores;
}