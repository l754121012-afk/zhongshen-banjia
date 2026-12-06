shader_type spatial;
varying vec3 world_pos;
varying vec3 normal_world;
void vertex(){
	world_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	normal_world=MODEL_NORMAL_MATRIX*NORMAL;
}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.5453);}
void fragment(){
	vec3 n=abs(normalize(normal_world));
	vec2 stone=n.y>.63?world_pos.xz:(n.x>n.z?world_pos.zy:world_pos.xy);
	float course=floor(stone.y*2.35);
	vec2 block=vec2(stone.x*.86+mod(course,2.)*.5,stone.y*2.35);
	vec2 d=min(fract(block),1.-fract(block));
	float width=max(fwidth(block.y),.025);
	float joint=1.-smoothstep(.0,width+.028,min(d.y,d.x*1.9));
	float speck=hash(floor(block));
	vec3 pigment=pow(COLOR.rgb,vec3(1.64));
	float neutral=1.-smoothstep(.065,.20,COLOR.g-COLOR.r);
	float erosion=neutral*(.055*joint+.065*(1.-speck));
	ALBEDO=pigment*(.88-erosion);
	ROUGHNESS=.88;
	SPECULAR=.13;
}
