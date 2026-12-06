shader_type spatial;
render_mode unshaded, cull_disabled;
void fragment(){
	ALBEDO = COLOR.rgb * vec3(1.6,1.04,.68);
	EMISSION = COLOR.rgb * vec3(.89,.48,.23);
}
