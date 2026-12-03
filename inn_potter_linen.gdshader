shader_type spatial;
render_mode cull_disabled;
uniform sampler2D linen : source_color, repeat_enable, filter_linear_mipmap;
uniform vec4 dye : source_color;
uniform bool woven_band = false;
uniform bool loose = false;
uniform bool apron = false;
uniform bool headwrap = false;
varying vec3 model_point;
varying vec3 model_normal;
void vertex(){
	model_point=VERTEX;
	model_normal=NORMAL;
	if(loose){VERTEX.z+=smoothstep(.05,1.,UV.y)*(.016*sin(TIME*2.7+UV.y*2.1)+.009*sin(TIME*4.6));}
}
void fragment(){
	vec2 uv=UV*vec2(4.,2.);
	float yarn=texture(linen,uv).r;
	vec2 sweep=vec2(atan(model_point.x,model_point.z),model_point.y);
	float fold_phase=sweep.y*26.+sweep.x*1.35+sin(sweep.x*2.1)*1.8;
	float fold=.5+.5*cos(fold_phase);
	float light=.80+.17*model_normal.y+.10*model_normal.x+.14*fold+.13*yarn;
	float edge=max(fwidth(UV.y),.008);
	float trim=woven_band ? 1.-smoothstep(.024,.024+edge,abs(UV.y-.22)) : 0.;
	trim+=woven_band ? 1.-smoothstep(.041,.041+edge,abs(UV.y-.41)) : 0.;
	if(headwrap){
		float selvedge=1.-smoothstep(.010,.018+edge,abs(UV.y-.21));
		float stitch=smoothstep(.14,.30,fract(UV.x*56.))*(1.-smoothstep(.65,.82,fract(UV.x*56.)));
		trim=.62*selvedge+.42*stitch*(1.-smoothstep(.015,.025+edge,abs(UV.y-.33)));
	}
	ALBEDO=mix(dye.rgb,vec3(.63,.40,.20),clamp(trim,0.,1.))*light;
	if(apron){
		float seam=min(abs(UV.x-.038),abs(UV.x-.962));
		float thread=(1.-smoothstep(.001,.004+fwidth(UV.x),seam))*smoothstep(.20,.37,fract(UV.y*36.));
		float hem=1.-smoothstep(.008,.014+fwidth(UV.y),abs(UV.y-.087));
		float rub=.14*exp(-dot((UV-vec2(.28,.33))*vec2(4.,4.),(UV-vec2(.28,.33))*vec2(4.,4.)));
		ALBEDO=mix(ALBEDO,vec3(.46,.38,.27),.46*thread+.43*hem+rub*(.45+.55*yarn));
	}
	float dx=texture(linen,uv+vec2(.009,0)).r-yarn;
	float dy=texture(linen,uv+vec2(0,.009)).r-yarn;
	NORMAL_MAP=normalize(vec3(-dx*.6,-dy*.6+.062*sin(fold_phase),1.))*.5+.5;
	ROUGHNESS=.87+.06*yarn;
	SPECULAR=.26;
}
