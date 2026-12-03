shader_type sky;

// High, wind-stretched cloud banks set the scale
// beyond the physical ridges. The moon and stars remain in world space.
uniform vec4 zenith:source_color=vec4(.075,.105,.19,1.);
uniform vec4 west:source_color=vec4(.36,.32,.39,1.);
uniform vec4 east:source_color=vec4(.24,.35,.42,1.);
void sky(){
	vec3 ray=EYEDIR;
	vec2 dir=normalize(ray.xz+vec2(.0001));
	float y=max(0.,ray.y);
	float side=.5+.5*dot(dir,vec2(.67,-.742));
	vec3 horizon=mix(west.rgb,east.rgb,side);
	vec3 air=mix(horizon,zenith.rgb,smoothstep(-.02,.58,y));
	float layers=sin(y*73.+dir.x*5.+.9*sin(dir.y*7.))+ .46*sin(y*144.-dir.y*8.);
	float cloud=smoothstep(.48,1.32,layers)*smoothstep(.025,.12,y)*(1.-smoothstep(.24,.47,y));
	air=mix(air,air*vec3(1.19,1.12,1.19),cloud*.65);
	float silver=pow(max(0.,dot(ray,normalize(vec3(42.,27.,-91.)))),18.);
	air+=vec3(.029,.038,.044)*silver;
	COLOR=air;
}
