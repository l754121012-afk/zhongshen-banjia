shader_type spatial;

// Follow the beam's long axis even when the timber is tilted into a brace.
uniform vec4 heartwood : source_color = vec4(.45,.28,.16,1.);
uniform vec4 rubbed : source_color = vec4(.73,.54,.31,1.);
varying vec3 stock;
void vertex() { stock=VERTEX; }
void fragment() {
	vec2 grain=vec2(UV.x,stock.y);
	float bend=sin(grain.y*1.34+grain.x*12.)*.45+sin(grain.y*.53)*.58;
	float cut=grain.x*37.+bend;
	float aa=max(fwidth(cut),.018);
	float groove=(1.-smoothstep(.025,.095+aa,abs(fract(cut)-.5)))*(1.-smoothstep(.16,.48,aa));
	float fibre=.5+.5*sin(cut*1.32+sin(grain.y*2.2));
	float wear=clamp(.24+.25*fibre+.13*sin(cut*.57)+.09*sin(stock.y*4.),0.,1.);
	ALBEDO=mix(heartwood.rgb,rubbed.rgb,wear)*(1.-groove*.38);
	ROUGHNESS=.91-.23*wear;
	SPECULAR=.22;
}
