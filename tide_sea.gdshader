shader_type spatial;
render_mode diffuse_burley;
uniform vec4 shallows:source_color=vec4(.25,.62,.61,1);
uniform vec4 deep:source_color=vec4(.10,.34,.49,1);
uniform bool open_cove=false;
uniform bool harbour_shelf=false;
varying vec2 coast;

float surface_height(vec2 p,float t) {
	float swell=sin(p.y*2.25+p.x*.38+sin(p.x*.44+p.y*.11+t*.16)*1.15+t*.76);
	float cross_chop=sin(p.y*4.14-p.x*.71+sin(p.x*.61-t*.22)*.92+t*1.37);
	return swell*.67+cross_chop*.33;
}
void vertex() {
	coast=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment() {
	vec2 p=coast;
	float t=TIME;
	float sea_distance = length(VERTEX);
	float nearby = 1.0 - smoothstep(34.0, 136.0, sea_distance);
	float long_swell = sin(p.y*.40+p.x*.13+sin(p.x*.058+t*.19)*1.8+t*.66);
	float h=surface_height(p,t);
	float dx=surface_height(p+vec2(.11,0.),t)-h;
	float dz=surface_height(p+vec2(0.,.11),t)-h;
	vec3 surface_normal = normalize(vec3(-dx*(.15+.34*nearby),1.,-dz*(.14+.33*nearby)-long_swell*.047));
	NORMAL=normalize((VIEW_MATRIX*vec4(surface_normal,0.)).xyz);
	float depth=.35+.20*sin(p.x*.041+p.y*.072)+.095*sin(p.y*.151-p.x*.061);
	vec3 body=mix(deep.rgb,shallows.rgb,depth);
	float patch=.5+.5*sin(p.x*.63+p.y*.34+sin(p.y*.47+t*.24)*1.4);
	float glint=smoothstep(.73,.98,h)*smoothstep(.39,.88,patch);
	float fresnel=pow(1.0-clamp(dot(NORMAL,VIEW),0.0,1.0),3.0);
	float seam=smoothstep(.58,.93,.63*h+.37*long_swell)*smoothstep(.20,.84,patch);
	vec3 cyan = mix(deep.rgb*.72,shallows.rgb,clamp(depth+.16*long_swell,0.,1.));
	body=mix(cyan,body,.25);
	body=mix(body,vec3(.088,.315,.385),fresnel*.53);
	ALBEDO=body*(.90+.075*h)+vec3(.103,.165,.151)*(glint*.79+seam*.57)*nearby;
	// A small broken highlight gives the eye a waterline in the sunset.
	// A full clearcoat-like reflection here competes with the working crane.
	ROUGHNESS=mix(.49,.56,nearby)*(1.0-.13*glint);
	SPECULAR=.25;
	if(harbour_shelf){
		// Within the harbour, water changes from the pale stone bed at the quay
		// to the blue of the open channel. Distant crests fade with their pixel size.
		float shelf=1.-smoothstep(15.,46.,p.y+3.*sin(p.x*.074)+2.*sin(p.x*.16));
		float broad=.5+.5*sin(p.x*.084+sin(p.y*.103)+p.y*.067);
		float windward=smoothstep(.20,.79,broad);
		vec2 eddy=vec2(.5*sin(p.y*.27+t*.11),.7*sin(p.x*.13-p.y*.14));
		float chop=surface_height(p+eddy,t);
		vec3 water=mix(vec3(.025,.127,.184),vec3(.077,.308,.275),shelf*(.83+.17*broad));
		water=mix(water,vec3(.075,.215,.269),fresnel*.36);
		float fleck=smoothstep(.73,.99,chop)*windward*nearby;
		ALBEDO=water*(.90+.13*broad)+vec3(.14,.23,.20)*fleck;
		float chop_distance=1.-smoothstep(25.,120.,sea_distance);
		surface_normal=normalize(vec3(surface_normal.x*(.48+.43*chop_distance),1.,surface_normal.z*(.45+.44*chop_distance)));
		NORMAL=normalize((VIEW_MATRIX*vec4(surface_normal,0.)).xyz);
		SPECULAR=.14+.055*windward;
		ROUGHNESS=.66-.11*windward;
		if(open_cove){
			float current=.5+.5*sin(.019*p.x+.008*p.y+sin(.012*p.y));
			vec3 teal=mix(vec3(.024,.175,.218),vec3(.042,.29,.28),current);
			float curls=.5+.5*sin(p.y*.48+.9*sin(p.x*.22)+.44*t);
			float ripples=smoothstep(.83,.99,curls)*smoothstep(.18,.88,patch);
			ALBEDO=teal+vec3(.073,.104,.087)*ripples*(.18+.82*nearby);
			float inlet_light=smoothstep(610.,860.,p.x)*(1.-smoothstep(1020.,1350.,p.x));
			float ribbon=.5+.5*sin(.014*p.x-.032*p.y+.72*sin(.024*p.x));
			vec3 reflected=mix(vec3(.035,.13,.18),vec3(.063,.32,.30),ribbon);
			EMISSION=teal*.44+inlet_light*reflected*.34;
			float fade=1.-smoothstep(110.,430.,sea_distance);
			NORMAL=normalize((VIEW_MATRIX*vec4(normalize(vec3(-dx*.16*fade,1.,-dz*.16*fade)),0.)).xyz);
		}
	}
}
