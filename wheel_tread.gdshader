shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;
instance uniform float opacity = .35;
void fragment() {
	vec2 p=UV*2.-1.;
	float width=1.-smoothstep(.55,1.,abs(p.y));
	float end=1.-smoothstep(.72,1.,abs(p.x));
	float tread=.53+.47*smoothstep(.20,.78,.5+.5*cos(29.*p.x+abs(p.y)*3.1));
	ALBEDO=vec3(.055,.044,.032);
	ALPHA=width*end*tread*opacity;
}
