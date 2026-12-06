shader_type spatial;
render_mode cull_disabled;
#include "res://road_soil.gdshaderinc"

varying vec2 ground_position;
void vertex() {
	ground_position=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment() {
	RoadSoil soil=sample_road_soil(ground_position,0.);
	ALBEDO=vineyard_trail(UV,UV2,soil);
	ROUGHNESS=.96;
	// The wheel court was paved in overlapping fans, with two wheel-polished tracks
	// and a damp gutter along the intake. Feather the apron back into the cart road.
	vec2 yard=ground_position-vec2(116.,21.6);
	if(abs(yard.x)<10.0 && abs(yard.y)<6.6){
		float grit=texture(aggregate,ground_position*.74).g;
		float border=max(abs(yard.x)-7.75,abs(yard.y)-4.7);
		float apron=1.-smoothstep(-.35,.85,border+(soil.seedbed-.5)*1.15);
		float band=floor(yard.y/.93);
		float u=yard.x+.83*mod(band,2.);
		float side=mod(u+1.64,3.28)-1.64;
		float sweep=length(vec2(side*.64,mod(yard.y,.93)+1.5));
		float along=atan(side*.64,mod(yard.y,.93)+1.5);
		float row=floor(sweep/.263);
		vec2 cell=vec2(sweep/.263,along*(10.+row*.85)+.5*mod(row,2.));
		vec2 seam=(.5-abs(fract(cell)-.5))*vec2(.263,.223);
		float gap=min(seam.x,seam.y)+(grit-.47)*.029;
		float aa=clamp(fwidth(gap),.003,.029);
		float face=smoothstep(.006-aa,.023+aa,gap);
		float block=fract(sin(dot(floor(cell)+band,vec2(41.12,13.71)))*3458.4);
		float rut=1.-smoothstep(.08,.48,abs(abs(yard.y+1.2)-.95));
		vec3 limestone=mix(vec3(.30,.27,.209),vec3(.48,.429,.32),.62*block+.38*grit);
		float damp=(1.-smoothstep(.08,.5,abs(yard.y-3.0)))*(.70+.30*grit);
		vec3 stone=mix(vec3(.244,.223,.174),limestone*(1.+.17*rut),face);
		ALBEDO=mix(ALBEDO,stone*(1.-.36*damp),apron);
		ROUGHNESS=mix(ROUGHNESS,.94-.23*rut-.25*damp,apron);
	}
}