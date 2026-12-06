shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
void vertex(){p=VERTEX;}
void fragment(){
	float ripple=length(p.xz-vec2(0.,.12))*24.-TIME*5.;
	float crest=smoothstep(.65,1.,sin(ripple))*(1.-smoothstep(.10,1.6,length(p.xz)));
	ALBEDO=mix(vec3(.025,.16,.137),vec3(.36,.59,.47),crest*.73);
	float jet=1.-smoothstep(.10,.42,length(p.xz));
	ALBEDO+=vec3(.12,.22,.19)*jet*(.54+.46*sin(p.y*43.-TIME*9.));
	ROUGHNESS=.23+.15*crest;SPECULAR=.48;
}
