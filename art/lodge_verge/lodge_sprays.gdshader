shader_type spatial;
render_mode cull_disabled, world_vertex_coords;
varying vec3 ink;
void vertex(){
	ink=pow(COLOR.rgb,vec3(1.70));
	float air=sin(TIME*1.43-VERTEX.x*.38-VERTEX.z*.22);
	VERTEX.xz+=vec2(.86,.41)*.034*air;
	// The volume of a cluster determines its lighting at driving distance.
	NORMAL=normalize(mix(NORMAL,vec3(0.,1.,0.),.52));
}
void fragment(){
	ALBEDO=ink*vec3(1.13,1.09,.91);
	BACKLIGHT=ALBEDO*.39;
	ROUGHNESS=.91;
}
