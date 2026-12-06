shader_type spatial;
render_mode cull_disabled;
uniform vec4 plaster:source_color;
uniform vec4 mineral:source_color=vec4(.18,.32,.37,1.);
uniform sampler2D lime : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float base_height=1.;
varying vec3 wall;
varying vec3 face;
void vertex(){
	wall=VERTEX*vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz));
	face=NORMAL;
}
void fragment(){
	vec2 p=vec2(abs(face.z)>.5?wall.x:wall.z,wall.y+base_height);
	vec3 grain=texture(lime,p*.68).rgb;
	vec3 broad=texture(lime,p*.12+vec2(.38,.12)).rgb;
	float brush=(.62*broad.b+.38*grain.r)-.48;
	float salt=smoothstep(.51,.77,.74*grain.g+.26*broad.r);
	float lower=1.-smoothstep(.62,.67,p.y+.10*brush);
	float belt=(1.-smoothstep(.026,.042,abs(p.y+.043*brush-.83)));
	vec3 white=plaster.rgb*(.89+.26*broad.r+.18*brush);
	white=mix(white,white*vec3(.87,.88,.76),(1.-smoothstep(.14,1.6,p.y))*.32);
	vec3 pigment=mix(mineral.rgb,white,salt*.31);
	ALBEDO=mix(white,pigment,lower*.94+belt*.72);
	float ledge=1.-smoothstep(.03,.45,base_height*2.-p.y);
	float drip=smoothstep(.44,.69,texture(lime,p*vec2(.97,.13)+.12).r);
	float coat=(.91+.125*grain.r+.072*broad.r)*(1.-.125*ledge*drip);
	ALBEDO*=coat;
	float relief=.031*grain.b+.023*broad.g;
	vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
	vec3 tx=cross(dy,NORMAL),ty=cross(NORMAL,dx);
	float det=dot(dx,tx);
	NORMAL=normalize(NORMAL-sign(det)*(tx*dFdx(relief)+ty*dFdy(relief))/max(abs(det),.0001));
	ROUGHNESS=.91+.065*salt;
	SPECULAR=.12;
}
