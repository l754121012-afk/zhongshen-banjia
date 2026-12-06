shader_type spatial;
render_mode cull_disabled,diffuse_burley;
uniform sampler2D linen : source_color, filter_linear_mipmap_anisotropic, repeat_enable;
uniform float draught = 0.0;

void vertex() {
	// Only the hem between the two leather keepers is free to lift.
	float loose = COLOR.g;
	float gust = sin(TIME * 8.5 + VERTEX.z * 9.0) + .37*sin(TIME*12. + VERTEX.z*17.);
	VERTEX.x -= loose * draught * (.010 + .014*gust);
	VERTEX.y += loose * draught * (.014 + .019*gust);
}

void fragment() {
	float along = UV.x;
	float fold = UV.y;
	float weave = dot(texture(linen,vec2(along*4.5,fold*3.)).rgb,vec3(.30,.53,.17));
	float coarse = .5+.5*sin(along*52.+.7*sin(fold*8.));
	float band = abs(abs(along-.5)-.355);
	float wide = 1.-smoothstep(.025,.03,band);
	float fine = 1.-smoothstep(.005,.008,abs(band-.045));
	vec3 dye = mix(vec3(.082,.118,.118),vec3(.22,.282,.256),.48+.33*coarse);
	dye = mix(dye,vec3(.44,.319,.170),wide*.96+fine*.84);
	float worn = smoothstep(.90,1.,COLOR.g);
	dye *= .82 + .27*weave + .08*coarse;
	dye = mix(dye,vec3(.31,.309,.235),worn*.35);
	float stitched=(1.-smoothstep(.010,.022,abs(fold-.91)))*step(.1,sin(along*272.));
	if (COLOR.b>.7) {
		dye *= .74+.16*sin(fold*4.+along*41.)+.08*cos(along*86.+fold*2.);
		dye=mix(dye,vec3(.41,.37,.245),stitched*.72);
	}
	ALBEDO = dye * mix(.46,1.,COLOR.r);
	ROUGHNESS=.90;
	SPECULAR=.17;
}
