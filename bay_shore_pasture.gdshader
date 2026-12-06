shader_type spatial;
render_mode cull_disabled;
uniform sampler2D aggregate : repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 world;
varying vec3 slope;
void vertex() {
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	slope=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment() {
	float scrub=texture(aggregate,world.xz*.068).g;
	float groves=texture(aggregate,world.xz*.028+vec2(.17,.32)).r;
	float gravel=texture(aggregate,world.xz*.31).b;
	vec3 field=mix(vec3(.28,.31,.16),vec3(.51,.54,.27),smoothstep(.13,.69,groves));
	field*=.79+.33*scrub+.09*gravel;
	float rock=smoothstep(.46,.82,1.-abs(slope.y))*.45;
	ALBEDO=mix(field,vec3(.51,.46,.36),rock);
	ROUGHNESS=.95;
}