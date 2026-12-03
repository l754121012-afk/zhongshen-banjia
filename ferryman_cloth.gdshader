shader_type spatial;
render_mode cull_disabled;
uniform bool shoulder=false;
uniform vec4 dye:source_color=vec4(.20,.315,.385,1.);
uniform vec4 thread:source_color=vec4(.68,.61,.425,1.);
varying vec3 cloth;
void vertex(){cloth=VERTEX;}
void fragment(){
	float a=atan(cloth.z,cloth.x);
	float y=UV.y;
	float fold=.5+.5*sin(a*11.+cloth.y*1.42+.44*sin(a*3.));
	float hem=shoulder?.62:.89;
	float jacquard=exp(-abs(y-hem-.027*sin(a*12.))*79.);
	float binding=exp(-abs(y-hem-.056)*150.);
	float embroidery=clamp(jacquard*.78+binding*.97,0.,1.);
	vec3 base=dye.rgb*(.67+.45*fold+.14*smoothstep(.15,.85,y));
	ALBEDO=mix(base,thread.rgb,embroidery);
	float grazing=pow(1.-abs(dot(normalize(NORMAL),normalize(VIEW))),3.);
	EMISSION=base*.18+grazing*vec3(.021,.046,.059);
	ROUGHNESS=.94-.21*embroidery;
}
