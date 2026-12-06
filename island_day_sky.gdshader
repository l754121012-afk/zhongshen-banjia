shader_type sky;
uniform vec4 zenith:source_color;
uniform vec4 horizon:source_color;
uniform vec4 ground:source_color;
uniform vec4 cloud_shade:source_color;
uniform vec4 cloud_lit:source_color;

#include "res://island_clouds.gdshaderinc"

void sky() {
	vec3 ray=EYEDIR;
	float y=max(0.,ray.y);
	float high=pow(clamp(y/.63,0.,1.),.56);
	vec3 air=mix(horizon.rgb,zenith.rgb,high);
	vec3 light_dir=LIGHT0_ENABLED?LIGHT0_DIRECTION:vec3(.1,.7,-.7);
	float sun_side = dot(ray.xz,normalize(light_dir.xz + vec2(.0001)));
	float warm_air = (1.-smoothstep(.0,.27,y))*smoothstep(-.68,.89,sun_side);
	air=mix(air,mix(horizon.rgb,vec3(.92,.685,.542),.39),warm_air*.63);
	float aureole=pow(max(0.,dot(ray,light_dir)),15.);
	air+=vec3(.065,.036,.014)*aureole;
	if(ray.y>0. && !AT_CUBEMAP_PASS) {
		vec2 p=ray.xz/(y+.18)*vec2(1.42,1.26)+vec2(2.7,4.8);
		p+=.49*(vec2(noise2(p*.83),noise2(p*.81+13.9))-.5);
		float mass=cumulus(p);
		float flank=cumulus(p-light_dir.xz*.13);
		float rim=clamp(.46+(mass-flank)*3.6,0.,1.);
		float coverage=smoothstep(.51,.67,mass)*smoothstep(.012,.10,y)*.76;
		air=mix(air,mix(cloud_shade.rgb,cloud_lit.rgb,rim),coverage);
	}
	COLOR=mix(ground.rgb,air,smoothstep(-.30,.01,ray.y));
}
