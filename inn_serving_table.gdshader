shader_type spatial;
uniform bool cloth=false;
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
		ALBEDO=oak*(1.-join*.23);
		ROUGHNESS=.77+.11*grain;
	}
}
