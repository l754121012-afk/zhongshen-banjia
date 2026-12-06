shader_type spatial;
render_mode diffuse_burley, specular_schlick_ggx;
uniform sampler2D canvas : source_color, repeat_enable, filter_linear_mipmap;
varying vec3 local;
void vertex(){local=VERTEX;}

void fragment(){
	float angle=atan(local.z,local.x);
	float waist=clamp(local.y+.5,0.,1.);
	float panels=angle*1.27324+.075*sin(waist*6.+angle);
	float edge=abs(fract(panels+.5)-.5);
	float aa=min(.10,max(.002,fwidth(edge)));
	float seam=(1.-smoothstep(.004,.017+aa,edge))*(1.-smoothstep(.38,.50,abs(local.y)));
	float top=smoothstep(.0,.48,local.y);
	float fold=.5+.5*cos(angle*11.+2.4*local.y+.72*sin(angle*3.));
	float fibre=texture(canvas,UV*vec2(4.,2.5)).r;
	float rolled=(1.-smoothstep(.018,.051+aa,edge))*(1.-seam);
	vec3 gold=mix(vec3(.49,.245,.073),vec3(.77,.475,.156),.39+.43*waist+.16*fold);
	gold*=.91+.15*fibre-.19*seam+.095*rolled-.14*top*(1.-fold);
	float stitch=(1.-smoothstep(.002,.012+aa,abs(edge-.024)))*smoothstep(.27,.50,fract(waist*32.))*(1.-smoothstep(.50,.78,fwidth(waist)*32.));
	ALBEDO=mix(gold,vec3(.77,.56,.27),stitch*.46);
	ROUGHNESS=.84+.10*fibre;
	SPECULAR=.26;
}