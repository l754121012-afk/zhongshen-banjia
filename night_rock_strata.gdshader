shader_type spatial;
varying vec3 bank;
void vertex(){bank=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
float hash(vec2 p){return fract(sin(dot(p,vec2(12.9898,78.233)))*43758.54);}
float field(vec2 p){
	vec2 g=floor(p),f=fract(p);f=f*f*(3.-2.*f);
	return mix(mix(hash(g),hash(g+vec2(1.,0.)),f.x),mix(hash(g+vec2(0.,1.)),hash(g+1.),f.x),f.y);
}
void fragment(){
	vec2 q=bank.xz*.23;
	float bedding=bank.y*.76+bank.x*.067-bank.z*.032+field(q*.84)*2.6;
	float seam=1.-smoothstep(.03,.22,abs(fract(bedding)-.48));
	float fleck=field(q*.52)+.28*field(q*3.86);
	float up=(INV_VIEW_MATRIX*vec4(NORMAL,0.)).y;
	float shrub=smoothstep(.62,.90,up)*smoothstep(.44,.81,fleck);
	vec3 mineral=pow(COLOR.rgb,vec3(1.49))*(.60+.34*fleck)*(1.-.10*seam);
	mineral=mix(mineral,mineral*vec3(.68,.88,.69),shrub*.8);
	float wet=1.-smoothstep(-.50,1.09,bank.y);
	ALBEDO=mineral*(1.-wet*.23);
	ROUGHNESS=.95-wet*.33;
	SPECULAR=.12;
}
