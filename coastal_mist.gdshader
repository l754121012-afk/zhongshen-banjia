shader_type fog;

uniform float cleared_to = -999.0;
uniform float weather = 1.0;

void fog() {
	vec3 shape = 2.0 * UVW - 1.0;
	vec2 shore = WORLD_POSITION.xz;
	float billow = sin(shore.x * .088 + shore.y * .051 + TIME * .13);
	float crosswind = sin(shore.y * .109 - shore.x * .039 - TIME * .08);
	shape.y += .21 * billow + .13 * crosswind;
	float falloff = 1.0 - smoothstep(.29, 1.0, dot(shape, shape));
	float wake = smoothstep(-4.0, 13.0, cleared_to - shore.x)
			* (1.0 - smoothstep(193.0, 235.0, cleared_to - shore.x));
	float wisp = .63 + .24 * billow + .13 * crosswind;
	DENSITY = .092 * falloff * wisp * weather * (1.0 - .86 * wake);
	ALBEDO = vec3(.73, .83, .88);
}
