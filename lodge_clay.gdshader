shader_type spatial;
uniform vec4 clay : source_color=vec4(.72,.38,.25,1.);
uniform vec4 slip : source_color=vec4(.89,.57,.36,1.);
uniform bool follow_roof=false;
varying vec3 p;
float h(vec2 a){return fract(sin(dot(a,vec2(34.73,67.41)))*19415.62);}
void vertex(){p=follow_roof ? VERTEX*vec3(length(MODEL_MATRIX[0].xyz),length(MODEL_MATRIX[1].xyz),length(MODEL_MATRIX[2].xyz)) : (MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 uv=p.xz*vec2(1.36,2.28);
	vec2 id=floor(uv);
	float lap=fract(uv.y);
	float lip=smoothstep(.018,.095+fwidth(uv.y),lap);
	float ridge=.5+.5*cos(uv.x*6.28318);
	float dust=.30+.38*h(id)+.17*ridge;
	ALBEDO=mix(clay.rgb,slip.rgb,dust)*(.76+.24*lip);
	ROUGHNESS=.87-.18*ridge;
}
