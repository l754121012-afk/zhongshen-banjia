shader_type spatial;
uniform sampler2D stone:repeat_enable,filter_linear_mipmap_anisotropic;
varying vec3 lp;
varying vec3 at;
void vertex(){lp=VERTEX;at=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	float g=texture(stone,vec2(lp.x+lp.z,lp.y)*.96+at.x*.027).r;
	float low=1.-smoothstep(-.40,-.02,lp.y+.075*(g-.5));
	float rust=smoothstep(.52,.82,g)*(1.-smoothstep(.12,.35,lp.y))*.28;
	float band=1.-smoothstep(.035,.056,abs(lp.y-.164+(g-.5)*.039));
	vec3 lime=mix(vec3(.42,.37,.275),vec3(.67,.60,.455),g);
	vec3 base=mix(lime,vec3(.24,.235,.178),.62*low+rust);
	ALBEDO=mix(base,vec3(.27,.34,.309),band*(.56-.14*g));
	ROUGHNESS=.93;SPECULAR=.12;
}
