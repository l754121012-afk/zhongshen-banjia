shader_type spatial;
uniform sampler2D timber : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec3 center;
uniform vec4 oil : source_color=vec4(.55,.40,.25,1.);
uniform float water_amount=0.0;
varying vec3 from_axle;
void vertex(){from_axle=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz-center;}
void fragment(){
	vec2 uv=UV * vec2(1.2,.75);
	vec3 sample_color=texture(timber,uv).rgb;
	float fiber=dot(sample_color,vec3(.32,.52,.16));
	float split=1.-smoothstep(.018,.075,min(UV.x,1.-UV.x));
	float varnish=clamp(.47+pow(fiber,.58)*1.35,.48,1.46);
	float damp=(.09+.85*(1.-smoothstep(-1.32,.77,from_axle.y+.52*from_axle.x)))*water_amount;
	vec3 oak=oil.rgb*varnish;
	ALBEDO=mix(oak,oak*vec3(.43,.57,.61),damp)*(1.+.12*split);
	ROUGHNESS=mix(.82,.30,damp);
	SPECULAR=.26+.25*damp;
}
