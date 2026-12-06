shader_type spatial;
render_mode cull_disabled;
uniform vec4 linen:source_color=vec4(.81,.74,.56,1.);
uniform vec4 indigo:source_color=vec4(.16,.42,.43,1.);
uniform float phase=0.;
varying float shelter;
void vertex(){
	float u=UV.x,v=UV.y;
	float sling=sin(u*3.14159);
	float slack=sling*(.12+.88*sin(v*3.14159));
	VERTEX.y+=slack*(.098*sin(TIME*1.62+v*4.+phase)+.034*sin(u*15.-TIME*2.8));
	shelter=slack;
}
void fragment(){
	vec2 weave=UV*vec2(401.,318.);
	float pin=1.-smoothstep(.015,.035,abs(fract(UV.x*3.)-.05));
	float wide=smoothstep(.16,.18,fract(UV.x*3.))*(1.-smoothstep(.72,.74,fract(UV.x*3.)));
	float seam=1.-smoothstep(.002,.012,min(fract(UV.x*3.),1.-fract(UV.x*3.)));
	float worn=.025*sin(UV.x*28.+UV.y*7.)+.025*cos(UV.x*71.-UV.y*31.);
	float tooth=dot(1.-smoothstep(vec2(.12),vec2(.48),fwidth(weave)),cos(weave*6.28))*.034;
	ALBEDO=mix(linen.rgb,indigo.rgb,wide*.89+pin*.43)*(1.+worn+tooth-.17*seam);
	BACKLIGHT=ALBEDO*.21;
	ROUGHNESS=.91;
	SPECULAR=.14;
}
