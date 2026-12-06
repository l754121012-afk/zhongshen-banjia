shader_type spatial;
render_mode cull_disabled;
uniform float travel=0.;
void fragment(){
	float path=fract((UV.y+travel)/2.62);
	float seam=1.-smoothstep(.008,.024,abs(path-.52));
	float stitch=step(.53,fract(UV.x*8.));
	float edge=smoothstep(.0,.17,min(UV.x,1.-UV.x));
	ALBEDO=mix(vec3(.14,.087,.051),vec3(.29,.18,.11),edge)+vec3(.39,.26,.12)*seam*stitch;
	ROUGHNESS=.87-.15*edge;
}
