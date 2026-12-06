shader_type spatial;
varying vec2 wall;
void vertex(){
	wall=VERTEX.xy*vec2(3.03,3.14);
}
void fragment(){
	vec2 band=wall*vec2(4.6,6.);
	band.x+=mod(floor(band.y),2.)*.5;
	vec2 id=floor(band);
	float tone=fract(sin(dot(id,vec2(32.1,43.91)))*12589.);
	vec2 cell=.5-abs(fract(band)-.5);
	float glaze=smoothstep(.005,.055+max(fwidth(band.x),fwidth(band.y))*.34,min(cell.x,cell.y));
	float blue=smoothstep(.22,.77,tone);
	vec3 face=mix(vec3(.042,.150,.129),vec3(.085,.245,.205),blue);
	float border=1.-smoothstep(.07,.14,abs(length(wall-vec2(0.,.02))-1.02));
	ALBEDO=mix(vec3(.24,.23,.18),mix(face,vec3(.39,.297,.16),border*.72),glaze);
	ROUGHNESS=mix(.94,.27+.09*tone,glaze);
	SPECULAR=.50;
}
