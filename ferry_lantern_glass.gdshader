shader_type spatial;
uniform float flame=0.;
varying vec3 glass;
void vertex(){glass=VERTEX;}
void fragment(){
	float a=atan(glass.z,glass.x);
	float rib=.5+.5*cos(a*10.);
	float centre=1.-smoothstep(.10,.58,abs(glass.y));
	float flutter=.93+.045*sin(flame*7.9)+.025*sin(flame*11.1);
	vec3 honey=mix(vec3(.43,.135,.026),vec3(.98,.67,.265),centre*(.65+.35*rib));
	ALBEDO=honey;EMISSION=honey*(.75+.8*centre)*flutter;
	ROUGHNESS=.27+.22*(1.-rib);METALLIC=.12;
}
