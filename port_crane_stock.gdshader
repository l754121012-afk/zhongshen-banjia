shader_type spatial;
varying vec3 stock;
void vertex(){ stock=VERTEX; }
void fragment(){
	vec2 cross_grain=vec2(stock.y,stock.z);
	float swale=sin(stock.x*.85)*.009+sin(stock.x*2.1+stock.y*2.)*.002;
	float cut=(cross_grain.x+cross_grain.y*.8+swale)*91.;
	float relief=(.5+.5*cos(cut))*(1.-smoothstep(.3,2.7,fwidth(cut)));
	float old=clamp(.34+.18*sin(stock.x*2.4+stock.y*47.)+.24*relief,0.,1.);
	ALBEDO=mix(vec3(.018,.070,.080),vec3(.089,.18,.165),old);
	ROUGHNESS=.83-.13*old;
}