shader_type spatial;
render_mode cull_disabled;

void vertex() {
	float drop = UV.y;
	VERTEX.x += .75 * sqrt(drop) + .045 * sin(TIME * 3.0 + drop * 6.0) * drop;
	VERTEX.x += (UV.x-.5)*drop*.48;
	VERTEX.z += .07 * sin(UV.x * 7.0 + TIME * 2.0 - drop * 12.0) * drop;
}

void fragment() {
	float rib = sin(UV.x * 31.0 + .8 * sin(UV.y * 13.0 - TIME * 4.5));
	float pulse = sin(UV.y * 29.0 - TIME * 9.0 + rib * 1.7);
	float foam = smoothstep(.65, 1.0, rib) * (.46 + .28 * pulse);
	foam += .36 * smoothstep(.76, 1.0, UV.y);
	ALBEDO = mix(vec3(.085,.42,.43), vec3(.74,.89,.78), foam);
	ROUGHNESS = .34;
}
