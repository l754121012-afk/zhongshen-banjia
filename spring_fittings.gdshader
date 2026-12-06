shader_type spatial;
render_mode cull_disabled;

uniform vec4 tint : source_color = vec4(.28,.39,.37,1.);
uniform float metal : hint_range(0.,1.) = .5;
varying vec3 local;
varying vec3 world;
void vertex() {
	local=VERTEX;
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
float noise3(vec3 p) {
	vec3 grid=floor(p), w=fract(p);
	w=w*w*(3.-2.*w);
	vec4 h=dot(grid,vec3(17.,59.,113.))+vec4(0.,17.,59.,76.);
	vec4 a=fract(sin(h)*43758.54);
	vec4 b=fract(sin(h+113.)*43758.54);
	vec4 m=mix(a,b,w.z);
	return mix(mix(m.x,m.y,w.x),mix(m.z,m.w,w.x),w.y);
}
void fragment() {
	float salt=noise3(world*12.)*.64+noise3(world*39.)*.36;
	float fleck=smoothstep(.62,.89,salt);
	float rim=pow(1.-clamp(dot(normalize(NORMAL),normalize(VIEW)),0.,1.),2.);
	ALBEDO=tint.rgb*(.77+.34*salt)+vec3(.038,.068,.052)*fleck+vec3(.052,.042,.024)*rim;
	METALLIC=metal*(1.-.55*fleck);
	ROUGHNESS=clamp(.68-.32*metal+.18*fleck,.28,.87);
	SPECULAR=.43;
}
