shader_type spatial;
uniform vec4 split_reed:source_color=vec4(.71,.51,.30,1.);
uniform vec4 shade:source_color=vec4(.42,.28,.17,1.);
void fragment(){
	vec2 p=UV*vec2(34.,8.);
	float course=fract(p.y);
	float aa=clamp(fwidth(p.y),.012,.45);
	float recess=1.-smoothstep(.04,.06+aa,min(course,1.-course));
	float overlap=sin(p.x*3.14159)*cos(floor(p.y)*3.14159);
	float reed=clamp(.65+overlap*.22-recess*.44,0.,1.);
	ALBEDO=mix(shade.rgb,split_reed.rgb,reed);
	ROUGHNESS=.85;
}
