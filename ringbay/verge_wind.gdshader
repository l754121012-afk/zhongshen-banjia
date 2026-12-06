shader_type spatial;
render_mode cull_disabled;
void vertex(){
	vec3 world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	float gust=sin(dot(world.xz,vec2(.12,.054))+TIME*1.8);
	VERTEX.x+=max(0.,VERTEX.y)*(.09*gust+.025*sin(world.z*.5+TIME*3.));
}
void fragment(){ALBEDO=COLOR.rgb;ROUGHNESS=.92;}
