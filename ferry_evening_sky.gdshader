shader_type sky;
uniform vec4 zenith:source_color=vec4(.045,.095,.205,1.);
uniform vec4 west:source_color=vec4(.29,.29,.41,1.);
uniform vec4 east:source_color=vec4(.18,.33,.46,1.);

float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
float field(vec2 p){
	vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}
void sky(){
	vec3 ray=EYEDIR;
	vec2 dir=normalize(ray.xz+vec2(.0001));
	float y=max(0.,ray.y);
	float side=.5+.5*dot(dir,vec2(.67,-.742));
	vec3 air=mix(mix(west.rgb,east.rgb,side),zenith.rgb,smoothstep(-.04,.40,y));
	// Project wind-raked vapour onto a high layer: no horizon or mountains are painted here.
	vec2 cloud_at=ray.xz/(y+.13)*vec2(1.6,2.4);
	float cloud=.54*field(cloud_at)+.29*field(cloud_at*1.91+6.)+.17*field(cloud_at*3.86+17.);
	float veil=smoothstep(.42,.69,cloud)*smoothstep(.0,.10,y);
	air=mix(air,air*.56+vec3(.003,.006,.012),veil*.82);
	float silver=pow(max(0.,dot(ray,normalize(vec3(42.,27.,-91.)))),23.);
	air+=vec3(.049,.063,.078)*silver*(.56+.44*cloud);
	COLOR=air;
}
