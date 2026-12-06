shader_type spatial;
render_mode cull_disabled;
uniform float throw_light=1.;
varying vec2 brass;

void vertex(){
	brass=VERTEX.xy;
}
void fragment(){
	float beating=.5+.5*sin(brass.y*44.+2.6*sin(brass.x*25.));
	float eye=clamp(dot(normalize(NORMAL),normalize(VIEW)),0.,1.);
	float crescent=smoothstep(.28,.95,.5+.5*sin(brass.y*5.-brass.x*3.+eye*5.));
	float lamp=pow(crescent,5.)*throw_light;
	ALBEDO=mix(vec3(.19,.22,.19),vec3(.61,.55,.34),eye*.42+beating*.085);
	EMISSION=mix(vec3(.06,.14,.15),vec3(.82,.48,.15),lamp)*(.44+.56*eye);
	METALLIC=.72;
	ROUGHNESS=.23+beating*.075;
}
