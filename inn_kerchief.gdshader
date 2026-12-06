shader_type spatial;
render_mode cull_disabled;
uniform sampler2D flax : source_color,repeat_enable,filter_linear_mipmap;
uniform vec3 dye_dark=vec3(.292,.063,.042);
uniform vec3 dye_light=vec3(.54,.148,.077);
void fragment(){
	float a=UV.x*6.283185;
	float fiber=texture(flax,UV*vec2(8.,2.8)).r;
	float fold=UV.y+.07*sin(a-.44);
	float edge=max(fwidth(fold),.003);
	float hem=1.-smoothstep(.011,.012+edge,abs(fold-.173));
	float stitch=smoothstep(.18,.37,fract(UV.x*96.))*(1.-smoothstep(.71,.91,fract(UV.x*96.)));
	float stitchline=1.-smoothstep(.011,.013+edge,abs(fold-.225));
	float lap=smoothstep(.0,.045,mod(fold+.09,.29))*(1.-smoothstep(.18,.29,mod(fold+.09,.29)));
	vec3 dye=mix(dye_dark,dye_light,.38+.27*fiber+.19*lap);
	ALBEDO=mix(dye,vec3(.64,.379,.188),.62*hem+.54*stitchline*stitch);
	vec2 textile=UV*vec2(8.,2.8);
	float warp=texture(flax,textile+vec2(.008,0.)).r-fiber;
	float weft=texture(flax,textile+vec2(0.,.008)).r-fiber;
	NORMAL_MAP=normalize(vec3(-warp*.8,-weft*.8+.08*sin(fold*48.),1.))*.5+.5;
	ROUGHNESS=.91;
	SPECULAR=.20;
}
