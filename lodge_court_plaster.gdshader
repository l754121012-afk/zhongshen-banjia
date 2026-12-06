shader_type spatial;
uniform sampler2D stone : repeat_enable, filter_linear_mipmap_anisotropic;
#include "res://quarry_limestone.gdshaderinc"
uniform float floor_y;
varying vec3 world;
varying vec3 face;
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;face=MODEL_NORMAL_MATRIX*NORMAL;}
void fragment(){
	float height=world.y-floor_y;
	vec2 p=vec2(abs(face.x)>abs(face.z)?world.z:world.x,height);
	float fine=texture(stone,p*1.4).r;
	float broad=texture(stone,p*.16+.3).g;
	float fleck=texture(stone,p*.64).b;
	vec3 limestone=mix(vec3(.38,.29,.19),vec3(.72,.61,.423),.29+.37*broad+.22*fine);
	float footing=.37+.17*broad+.08*fleck;
	float row=floor((p.y+.27*p.x*.03)/.255);
	vec2 course=vec2(p.x/.64+.5*mod(row,2.)+.05*sin(row*2.7),p.y/.255);
	vec2 brick=abs(fract(course)-.5);
	float joint=smoothstep(.427,.49,max(brick.x,brick.y)+(fleck-.5)*.07);
	float id=fract(sin(dot(floor(course),vec2(12.91,72.27)))*1438.83);
	vec3 block=mix(vec3(.24,.19,.135),vec3(.51,.413,.293),.18+.39*id+.36*fine);
	block=mix(block,vec3(.32,.282,.207),joint*.83);
	float edge=smoothstep(footing-.023,footing+.039,height);
	vec3 section=quarry_section(stone,world,face,.64);
	block=quarry_limestone(block,section,face.y,0.);
	vec3 face_color=mix(block,limestone,edge);
	float damp=(1.-smoothstep(-.04,.31,height))*smoothstep(.29,.68,broad);
	ALBEDO=mix(face_color,face_color*vec3(.56,.63,.57),damp);
	ROUGHNESS=.89+.075*fine;
}
