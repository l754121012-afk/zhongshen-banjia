shader_type spatial;
uniform bool cloth=false;
uniform sampler2D oak_scan : repeat_enable, filter_linear_mipmap;
varying vec3 point;
void vertex(){point=VERTEX;}
void fragment(){
	if (cloth) {
		float stripe=abs(abs(point.x)-.365);
		float trim=(1.-smoothstep(.013,.026,stripe)) + .65*(1.-smoothstep(.009,.019,abs(stripe-.07)));
		float grain=sin(point.z*109.)*sin(point.x*146.);
		grain*=1.-smoothstep(.012,.060,fwidth(point.x));
		ALBEDO=mix(vec3(.057,.133,.14),vec3(.49,.405,.264),clamp(trim,0.,1.))*(.97+.04*grain);
		ROUGHNESS=.91;
	} else {
		float plank=floor((point.z+.5)*4.);
		float ripple=point.z*27.+.21*sin(point.x*9.+plank)+.09*cos(point.x*21.-point.z);
		float grain=.5+.5*cos(ripple*6.283);
		float join=1.-smoothstep(.014,.034,abs(fract((point.z+.5)*4.+.5)-.5));
		float worn=smoothstep(.35,.9,.5+.3*cos(point.x*5.5-point.z*7.)+.18*grain);
		vec3 oak=mix(vec3(.229,.133,.075),vec3(.362,.246,.151),.32+.42*worn+.19*grain);
		vec2 uv=vec2(point.x*.88+.22*plank,point.z*2.6+.13*plank);
		vec3 scan=texture(oak_scan,uv).rgb;
		float pore=clamp(.5+(scan.r-.5)*1.8,0.,1.);
		oak=mix(vec3(.123,.067,.033),vec3(.494,.325,.173),.18+.41*pore+.21*worn+.13*scan.b);
		ALBEDO=oak*(.80+.20*scan.g)*(1.-join*.33);
		ROUGHNESS=.77+.11*grain;
	}
}
