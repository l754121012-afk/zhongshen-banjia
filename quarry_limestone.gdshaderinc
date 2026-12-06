// Strike and bedding are measured in game metres. Carved blocks and cliffs
// share the same mineral grain at arm's length, with folded beds on outcrops.
vec2 quarry_face_uv(vec3 q_point, vec3 q_n) {
	vec3 q_a = abs(q_n);
	if (q_a.y > max(q_a.x, q_a.z) * 1.12) return q_point.xz;
	return vec2(q_a.x > q_a.z ? q_point.z : q_point.x, q_point.y);
}

// R is broad erosion, G is chipped grain and B is the inclined bedding edge.
vec3 quarry_section(sampler2D q_grain_map, vec3 q_point, vec3 q_n, float q_bed_height) {
	vec2 q_face = quarry_face_uv(q_point, q_n);
	float q_scale = max(.22, q_bed_height);
	vec2 q_field = texture(q_grain_map, q_face * .082 + vec2(.31,.54)).rg;
	float q_sand = texture(q_grain_map, q_face * 1.31 + vec2(.11,.79)).b;
	float q_depth = (q_point.y + q_point.x*.087 - q_point.z*.16) / q_scale;
	float q_bed = q_depth + .31*sin(q_point.x*.21+q_point.z*.09) + .53*q_field.g;
	float q_joint_dist = abs(fract(q_bed)-.5);
	float q_aa = min(.18, fwidth(q_bed));
	float q_joint = (1.-smoothstep(.022,.13+q_aa,q_joint_dist))*smoothstep(.16,.63,q_field.r);
	return vec3(q_field.r,q_sand,q_joint);
}

vec3 quarry_limestone(vec3 q_pigment, vec3 q_sample_data, float q_facing_up, float q_damp) {
	float q_clay = smoothstep(.20,.72,q_sample_data.x);
	vec3 q_warm = q_pigment * vec3(1.08,.98,.82);
	vec3 q_chalk = q_pigment * vec3(1.08,1.12,1.17);
	vec3 q_strata = mix(q_warm,q_chalk,q_clay) * (.83+.25*q_sample_data.x+.075*q_sample_data.y);
	q_strata *= 1.-q_sample_data.z * mix(.32,.08,smoothstep(.3,.85,q_facing_up));
	float q_moisture = clamp(q_damp,0.,1.);
	return mix(q_strata,q_strata*vec3(.50,.64,.64),q_moisture);
}

// R: measured surface relief. G: crevice occlusion. B: de-lit rock luminance.
// Keep the site's own pigments and weather line when the stone is cut into blocks.
vec3 quarry_scan_color(vec3 pigment, vec3 scan, float strength) {
	float cavity = mix(.69,1.0,smoothstep(.07,.79,scan.g));
	float reflected = mix(.71,1.27,scan.b);
	return pigment * mix(1.0,cavity*reflected,strength);
}

vec3 quarry_scan_normal(vec3 view_pos,vec3 base_normal,float relief) {
	vec3 dx=dFdx(view_pos), dy=dFdy(view_pos);
	vec3 s=cross(dy,base_normal), t=cross(base_normal,dx);
	float area=dot(dx,s);
	return normalize(base_normal - sign(area)*(s*dFdx(relief)+t*dFdy(relief))/max(abs(area),.00001));
}
