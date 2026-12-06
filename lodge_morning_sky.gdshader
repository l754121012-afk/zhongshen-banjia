shader_type spatial;
render_mode unshaded, cull_front, shadows_disabled, fog_disabled, depth_draw_never;
uniform float strength = 0.;
uniform vec4 zenith : source_color = vec4(.24,.53,.75,1.);
uniform vec4 horizon : source_color = vec4(.78,.84,.84,1.);
uniform vec4 cloud_shadow : source_color = vec4(.65,.72,.78,1.);
uniform vec4 cloud_light : source_color = vec4(1.,.94,.80,1.);
varying vec3 position_in_world;

#include "res://island_clouds.gdshaderinc"
void vertex() { position_in_world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz; }
void fragment() {
	vec3 ray=normalize(position_in_world-CAMERA_POSITION_WORLD);
	float y=max(ray.y,0.);
	// Morning light leaks between separate banks of cloud. Their slow drift
	// follows one wind direction at every driving and orbit camera angle.
	vec2 p=ray.xz/(y+.20)*vec2(1.43,1.27)+vec2(2.7,4.8)+TIME*vec2(.0062,-.0021);
	vec2 curl=vec2(noise2(p*.83),noise2(p*.81+13.9));
	p+=.49*(curl-.5);
	float mass=cumulus(p);
	float silhouette=smoothstep(.502,.623,mass);
	float body=cumulus(p*.98+vec2(-.093,.104));
	float rim=clamp(.47+(mass-body)*4.2+.26*noise2(p*2.7),0.,1.);
	float high=pow(clamp(y/.60,0.,1.),.61);
	vec3 sky=mix(horizon.rgb,zenith.rgb,high);
	vec3 toward_sun=normalize(vec3(-.673,.588,.437));
	float light=pow(max(dot(ray,toward_sun),0.),13.);
	sky+=vec3(.11,.065,.026)*light;
	vec3 cloud=mix(cloud_shadow.rgb,cloud_light.rgb,rim);
	float vapour=silhouette*smoothstep(.008,.126,y)*.91;
	ALBEDO=mix(sky,cloud,vapour);
	ALPHA=strength*smoothstep(-.023,.024,ray.y);
}
