shader_type spatial;

varying vec3 cloth_point;

void vertex() {
	cloth_point = VERTEX;
}

void fragment() {
	vec2 threads = cloth_point.xz * 53.0;
	vec2 detail = 1.0 - smoothstep(vec2(0.10), vec2(0.60), fwidth(threads));
	vec2 yarn = cos(threads * 6.28318) * detail;
	float over = sin(threads.x * 3.14159) * sin(threads.y * 3.14159);
	float weave = mix(yarn.x, yarn.y, smoothstep(-0.3, 0.3, over));
	float radius = length(cloth_point.xz);
	float seam = 1.0 - smoothstep(0.004, 0.016, abs(radius - 0.357));
	ALBEDO = mix(vec3(0.16,0.41,0.34), vec3(0.62,0.53,0.31), seam) * (1.0 + 0.18 * weave);
	ROUGHNESS = 0.94;
}
