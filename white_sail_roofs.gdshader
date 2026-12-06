shader_type spatial;
render_mode cull_disabled;
uniform vec4 clay:source_color=vec4(.65,.33,.19,1.);
uniform sampler2D grain:repeat_enable,filter_linear_mipmap_anisotropic;
varying vec3 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	float joint=smoothstep(.015,.12,UV.y);
	float pores=texture(grain,p.xz*1.3+p.y*.11).r;
	float lichen=texture(grain,p.xz*.16).g;
	float lip=smoothstep(.84,.99,UV.y);
	vec3 baked=clay.rgb*COLOR.rgb*mix(.77,1.24,pores);
	baked=mix(baked,vec3(.38,.297,.192),smoothstep(.46,.68,lichen)*.24);
	ALBEDO=baked*(.78+.22*joint+.10*lip);
	ROUGHNESS=.86+.09*lichen;
}