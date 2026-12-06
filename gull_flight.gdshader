shader_type spatial;
render_mode cull_disabled;

void vertex(){
	if(UV.x>.5){
		float span=abs(VERTEX.z);
		float wing=sign(VERTEX.z);
		float bend=INSTANCE_CUSTOM.r*1.25-.50;
		float angle=wing*bend*(.57+.43*smoothstep(.12,.68,span));
		mat2 turn=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)));
		VERTEX.zy=turn*VERTEX.zy;
		NORMAL.zy=turn*NORMAL.zy;
	}
}
void fragment(){
	ALBEDO=COLOR.rgb;
	ROUGHNESS=.86;
}
