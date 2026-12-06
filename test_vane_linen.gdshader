shader_type spatial;
render_mode cull_disabled;

uniform vec4 linen : source_color = vec4(.84,.72,.50,1.);
uniform vec4 dyed : source_color = vec4(.38,.51,.43,1.);

void fragment() {
	vec2 uv=UV;
	float footprint=max(fwidth(uv.y),.002);
	float stripe=1.-smoothstep(.048-footprint,.048+footprint,abs(uv.y-.76));
	float edges=min(min(uv.x,1.-uv.x),min(uv.y,1.-uv.y));
	float hem=1.-smoothstep(.018,.025+fwidth(edges),edges);
	vec2 threads=uv*vec2(51.,83.);
	vec2 weave=cos(6.28318*threads)*exp(-4.*fwidth(threads));
	vec3 cloth=mix(linen.rgb,dyed.rgb,stripe*.92);
	ALBEDO=cloth*(.96+.034*(weave.x+weave.y)-hem*.18);
	ROUGHNESS=.92;
	BACKLIGHT=cloth*.18;
}
