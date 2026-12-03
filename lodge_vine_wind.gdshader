shader_type spatial;
render_mode cull_disabled,world_vertex_coords;
varying vec3 tint;
void vertex(){
	tint=pow(COLOR.rgb,vec3(2.15));
	float breeze=sin(TIME*1.43-VERTEX.x*.38-VERTEX.z*.22);
	float ripple=sin(TIME*2.8+VERTEX.z*2.4+VERTEX.x);
	VERTEX.xz+=vec2(.86,.41)*UV.x*(.041*breeze+.009*ripple);
	VERTEX.y+=UV.x*.015*ripple;
}
void fragment(){
	ALBEDO=tint;
	BACKLIGHT=tint*.23*UV.x;
	ROUGHNESS=.92;
}
