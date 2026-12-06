shader_type spatial;
uniform sampler2D atlas:source_color,filter_linear_mipmap_anisotropic,repeat_disable;
varying vec3 stone;
varying vec3 axis;
void vertex(){stone=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;axis=normalize(MODEL_NORMAL_MATRIX*NORMAL);}
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.54);}
void fragment(){
	vec3 n=abs(axis);
	vec2 uv=n.y>.6?stone.xz:(n.x>n.z?stone.zy:stone.xy);
	vec2 raw=uv/3.2;
	vec3 sample_stone=textureGrad(atlas,vec2(.002)+fract(raw)*.495,dFdx(raw)*.495,dFdy(raw)*.495).rgb;
	float grain=clamp(dot(sample_stone,vec3(.30,.54,.16))/.48,.37,1.52);
	vec2 courses=uv*vec2(.98,2.7);
	courses.x+=mod(floor(courses.y),2.)*.50;
	vec2 cell=floor(courses);
	vec2 d=min(fract(courses),1.-fract(courses));
	float seam=smoothstep(.01,max(.07,fwidth(courses.y)),min(d.y,d.x*1.70));
	float dye=.80+.26*hash(cell);
	vec3 dry=mix(vec3(.105,.093,.080),vec3(.32,.274,.202)*dye*(.65+.35*grain),seam);
	float stain=smoothstep(-.60,.22,stone.y+.12*grain);
	ALBEDO=mix(dry*vec3(.32,.50,.49),dry,stain);
	ROUGHNESS=mix(.38,.86,stain);
	SPECULAR=.24;
}
