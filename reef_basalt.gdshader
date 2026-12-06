shader_type spatial;
render_mode cull_disabled;
uniform float sounding;
uniform float mirror;
uniform vec2 from_mirror;
varying vec3 stone;
varying vec3 face_direction;
void vertex(){
	stone=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	face_direction=normalize(mat3(MODEL_MATRIX)*NORMAL);
}
void fragment(){
	float seam=stone.y*9.+stone.x*.76+stone.z*.38+.19*sin(stone.x*3.1);
	float bed=smoothstep(.48,.91,.5+.5*sin(seam));
	float wet=1.-smoothstep(-.53,-.17,stone.y);
	float lip=1.-smoothstep(.026,.13,abs(stone.y+.51+.025*sin(stone.x*4.+TIME*.88)));
	float incoming=max(0.,dot(face_direction.xz,from_mirror))+.16*max(0.,face_direction.y);
	float glaze=mirror*incoming*(.68+.32*bed);
	vec3 slate=mix(vec3(.049,.065,.078),vec3(.105,.119,.129),bed*.68+max(0.,face_direction.y)*.29);
	ALBEDO=mix(slate,slate*vec3(.42,.60,.65),wet);
	ROUGHNESS=mix(.86,.26,wet);
	SPECULAR=.37;
	EMISSION=vec3(.055,.23,.21)*sounding*lip+vec3(.91,.47,.12)*glaze*(.21+.79*wet);
}
