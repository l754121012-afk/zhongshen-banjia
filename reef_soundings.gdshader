shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;

uniform vec2 shoal;
uniform float boundary;
uniform float reading;
uniform float urgency;
uniform float arrival;
varying vec2 sea;

void vertex() {
	sea = (MODEL_MATRIX * vec4(VERTEX, 1.)).xz;
}

void fragment() {
	vec2 delta = sea - shoal;
	float theta = atan(delta.y, delta.x);
	float dist = length(delta);
	float weathered = .16 * sin(theta * 3. + shoal.x) + .09 * sin(theta * 7. - shoal.y);
	float edge = dist - boundary - weathered;
	float channel = .10 * sin(delta.y * 4.7 + TIME) + .045 * sin(delta.x * 9. - TIME * .8);
	float wash = .5 + .5 * sin(edge * 8. - TIME * 2.2 + channel * 4.);
	float shoaling = smoothstep(-1.25, -.24, edge) * (1. - smoothstep(.0, 1.15, edge));
	float breakers = smoothstep(.48, .91, wash) * shoaling;
	float contour = 1. - smoothstep(.025, .12, abs(edge + channel));
	float scour = smoothstep(-.9, .0, edge) * (1. - smoothstep(.1, 1.45, edge));
	float ripple = 1. - smoothstep(.06, .26, abs(edge - mix(1.38, -.35, arrival)));
	vec3 wet = mix(vec3(.08, .33, .34), vec3(.68, .24, .11), urgency);
	vec3 cap = mix(vec3(.51, .83, .75), vec3(1.1, .67, .38), urgency);
	ALBEDO = mix(wet, cap, max(breakers, contour));
	ALPHA = reading * clamp(.14 * scour + .48 * breakers + .58 * contour + .36 * ripple * scour * (1. - arrival), 0., .88);
}
