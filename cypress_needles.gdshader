shader_type spatial;
render_mode cull_disabled,world_vertex_coords;
uniform sampler2D foliage:repeat_enable,filter_linear_mipmap_anisotropic;
varying vec3 point;
void vertex(){
	point=VERTEX;
	VERTEX.xz+=vec2(.023,.011)*sin(TIME*1.42+point.z*.45+point.y*.57);
}
void fragment(){
	vec2 q=point.xz*.69+point.y*vec2(.37,-.47);
	float fine=texture(foliage,q*3.6).r;
	float group=texture(foliage,q*.72).g;
	float cover=1.;
	if(COLOR.a<.40){
		float t=1.-UV.y;
		float body=abs(UV.x-.5)*2.;
		float flange=(.18+.59*sin(3.14159*pow(t,.77))+.13*(1.-t));
		float scales=.74+.26*sin(t*52.+body*4.);
		cover=smoothstep(-.08,.12,flange*scales-body);
	}
	vec3 tint=pow(COLOR.rgb,vec3(1.83));
	ALBEDO=tint*mix(vec3(.52,.65,.54),vec3(1.30,1.22,.91),.25*group+.57*fine+.12);
	BACKLIGHT=ALBEDO*.22;
	ROUGHNESS=.95;
	ALPHA=cover;
	ALPHA_SCISSOR_THRESHOLD=.37;
}
