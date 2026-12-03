shader_type spatial;
render_mode unshaded, shadows_disabled, depth_draw_never;
instance uniform float density=.17;
void fragment(){
	float through=max(dot(normalize(NORMAL),normalize(VIEW)),0.);
	ALBEDO=vec3(.48,.375,.247);
	ALPHA=density*through*through;
}
