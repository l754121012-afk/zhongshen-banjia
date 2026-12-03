shader_type spatial;
uniform vec4 chalk : source_color = vec4(.83,.76,.62,1.);
uniform vec4 ochre : source_color = vec4(.70,.57,.43,1.);
uniform vec4 azure : source_color = vec4(.27,.49,.52,1.);
uniform vec4 grout : source_color = vec4(.55,.49,.39,1.);
varying vec2 court;
float h(vec2 p){return fract(sin(dot(p,vec2(27.13,71.71)))*13763.59);}
void vertex(){court=VERTEX.xz*vec2(9.8,5.8);}
void fragment(){
	vec2 uv=court+vec2(4.9,2.9);
	float edge=min(min(uv.x,9.8-uv.x),min(uv.y,5.8-uv.y));
	vec2 bed=uv*vec2(1.65,2.65);
	bed.x+=mod(floor(bed.y),2.)*.5;
	vec2 id=floor(bed);
	vec2 joint=min(fract(bed),1.-fract(bed));
	float cut=smoothstep(.012,.035+max(fwidth(bed.x),fwidth(bed.y))*.35,min(joint.x,joint.y));
	vec3 stone=mix(ochre.rgb,chalk.rgb,.44+.54*h(id));
	stone=mix(grout.rgb,stone,cut);
	float along=min(uv.y,5.8-uv.y)<min(uv.x,9.8-uv.x)?uv.x:uv.y;
	float course=abs(fract(along/.73)-.5)*2.;
	float weave=abs(edge-(.29+.15*course));
	float enamel=1.-smoothstep(.028,.044+fwidth(edge),weave);
	float border=max(1.-smoothstep(.02,.037,abs(edge-.12)),1.-smoothstep(.022,.044,abs(edge-.51)));
	vec2 chip=abs(fract(uv*12.)-.5);
	float gap=smoothstep(.37,.49,max(chip.x,chip.y));
	stone=mix(stone,azure.rgb,clamp(enamel+border,0.,1.)*(.92-.24*gap));
	float grain=h(floor(uv*50.))-.5;
	ALBEDO=stone*(1.+.047*grain);
	ROUGHNESS=.91-.22*enamel;
}
