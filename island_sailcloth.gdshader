shader_type spatial;
render_mode cull_disabled;

// UV.y runs down from the spar. Keep the tied head and the clew steady.
uniform bool family = false;
uniform vec4 pigment : source_color = vec4(.69,.24,.18,1.);
uniform vec4 bleached : source_color = vec4(.91,.74,.51,1.);
varying float fold;

void vertex() {
	float free_edge = UV.y*smoothstep(.0,.22,UV.x)*(1.-smoothstep(.77,1.,UV.x));
	float phase = TIME*1.75 + UV.y*3.8 - UV.x*4.5;
	fold = sin(phase) + .24*sin(phase*2.6);
	VERTEX.z += free_edge*.076*fold;
	NORMAL = normalize(NORMAL+vec3(free_edge*.075*cos(phase),free_edge*.065*sin(phase),0.));
}

void fragment() {
	vec2 uv = UV;
	float angle = uv.x+.065*uv.y;
	float bolt = abs(fract(angle*4.)-.5);
	float seam = 1.-smoothstep(.008,.016+fwidth(angle)*3.,bolt);
	float salt = .5+.5*sin(uv.x*14.+sin(uv.y*11.))*sin(uv.y*7.+uv.x*9.);
	vec3 cloth = mix(pigment.rgb,bleached.rgb,.07+.10*salt+.13*uv.y);
	if(family) {
		// Undyed tape crossed the panels before the household dipped the sail.
		float stripe = abs(uv.y-.245-.029*uv.x);
		float tape = 1.-smoothstep(.018,.021+fwidth(uv.y),stripe);
		cloth = mix(cloth,bleached.rgb,tape*.88);
		vec2 patch_uv = vec2(uv.x-.18*uv.y,uv.y+.10*uv.x);
		vec2 box = abs(patch_uv-vec2(.616,.78))-vec2(.121,.082);
		float border = max(box.x,box.y);
		cloth = mix(cloth,pigment.rgb*.68,1.-smoothstep(-.002,.004,border));
		float hem = 1.-smoothstep(.002,.005+fwidth(border),abs(border+.013));
		float thread = smoothstep(-.45,.45,cos((patch_uv.x+patch_uv.y)*280.));
		cloth = mix(cloth,bleached.rgb,hem*thread*.72);
	}
	float grain = sin(uv.x*690.)*sin(uv.y*610.);
	float resolved = 1.-smoothstep(.0008,.003,fwidth(uv.x)+fwidth(uv.y));
	ALBEDO = cloth*(1.+.055*grain*resolved+.045*fold)*(1.-seam*.26);
	ROUGHNESS = .91;
	BACKLIGHT = cloth*.15;
}
