shader_type spatial;
instance uniform float signal=0.;
varying vec2 lens_point;
void vertex(){lens_point=VERTEX.xz*2.;}
void fragment(){
	float radius=length(lens_point);
	float cut=.5+.5*cos(radius*29.);
	float stopped=step(1.5,signal);
	float reversing=step(.5,signal)*(1.-stopped);
	float center=1.-smoothstep(.39,.51,radius);
	vec3 ruby=mix(vec3(.22,.024,.016),vec3(.9,.047,.013),stopped);
	vec3 tint=mix(ruby,vec3(.86,.67,.39),reversing*center);
	ALBEDO=tint*(.68+.32*cut);
	EMISSION=tint*(.08+stopped*(.68+center*.4)+reversing*center*.60);
	ROUGHNESS=.24+.12*cut;
	SPECULAR=.74;
}
