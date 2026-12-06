shader_type spatial;
uniform vec4 raised:source_color=vec4(.64,.51,.29,1.);
uniform vec4 oxide:source_color=vec4(.19,.35,.31,1.);
uniform sampler2D aggregate:repeat_enable,filter_linear_mipmap;
varying vec3 point;
varying vec3 face;
void vertex(){
	point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	face=normalize(MODEL_NORMAL_MATRIX*NORMAL);
}
void fragment(){
	vec3 weights=pow(abs(normalize(face)),vec3(5.));
	weights/=max(.001,dot(weights,vec3(1.)));
	float grain=dot(weights,vec3(texture(aggregate,point.zy*2.2).r,texture(aggregate,point.xz*2.2).r,texture(aggregate,point.xy*2.2).r));
	float patina=smoothstep(.33,.65,grain+.09*sin(point.y*9.+point.z*3.));
	ALBEDO=mix(raised.rgb,oxide.rgb,.68*patina);
	ROUGHNESS=mix(.34,.74,patina);
	METALLIC=.58-.29*patina;
}