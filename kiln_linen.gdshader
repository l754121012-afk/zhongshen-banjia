shader_type spatial;
render_mode cull_disabled;
uniform sampler2D linen : source_color, repeat_enable, filter_linear_mipmap;
uniform vec4 dye : source_color = vec4(.69,.25,.145,1.);
uniform vec4 selvedge : source_color = vec4(.98,.79,.50,1.);
uniform bool woven_band = false;
uniform bool loose = false;
varying float across;
void vertex() {
	across = UV.y;
	if (loose) {
		float tip = smoothstep(.05,1.,UV.y);
		VERTEX.z += tip * (.016*sin(TIME*2.7 + UV.y*2.1) + .009*sin(TIME*4.6));
	}
}
void fragment() {
	vec3 yarn = texture(linen,UV*vec2(3.,1.5)).rgb;
	float thread = clamp((yarn.r-.42)*.62,-.12,.22);
	float band = 0.;
	if (woven_band) {
		float edge = max(fwidth(across),.007);
		band = 1.-smoothstep(.033,.033+edge,abs(across-.22));
		band += 1.-smoothstep(.052,.052+edge,abs(across-.41));
	}
	vec3 fabric = mix(dye.rgb,selvedge.rgb,clamp(band,0.,1.));
	ALBEDO = fabric * (.97+thread);
	ROUGHNESS = .86+.11*thread;
	EMISSION = fabric*.09;
}
