shader_type spatial;
render_mode cull_disabled;
uniform float contact=0.;
uniform float seconds=0.;
varying vec2 plane;
void vertex(){plane=VERTEX.xz;}
void fragment(){
	float r=length(plane);
	float edge=smoothstep(.187,.215,r);
	float swirl=sin(plane.x*35.+sin(plane.y*24.))*cos(plane.y*31.-plane.x*11.);
	float ring=exp(-pow((r-fract(seconds*1.6)*.27)/.018,2.))*contact;
	vec3 broth=mix(vec3(.42,.103,.028),vec3(.69,.256,.041),.53+.31*swirl);
	ALBEDO=mix(broth,vec3(.75,.40,.09),edge*.44+ring*.34);
	ROUGHNESS=.30+.06*swirl;
	SPECULAR=.48;
}
