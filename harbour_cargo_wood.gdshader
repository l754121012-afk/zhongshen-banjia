shader_type spatial;
uniform sampler2D wood : repeat_enable,filter_linear_mipmap_anisotropic;
uniform vec4 stain:source_color=vec4(.61,.45,.29,1.);
uniform bool round_staves=false;
varying vec3 lp;
varying vec3 face;
void vertex(){lp=VERTEX;face=NORMAL;}
void fragment(){
	vec3 n=abs(normalize(face));
	vec2 board=n.y>.65 ? lp.xz : (n.z>n.x ? lp.xy:lp.zy);
	if(round_staves && n.y<.65){board=vec2(UV.x*3.08,UV.y*1.30);}
	float pitch=round_staves?.175:.205;
	float row=floor(board.x/pitch+.43);
	float seed=fract(sin(row*46.37+4.73)*4375.91);
	float phase=fract(board.x/pitch+.43);
	float aa=min(.23,fwidth(board.x)/pitch);
	float seam=smoothstep(.018,.075+aa,min(phase,1.-phase));
	vec2 uv=vec2(board.x*.98+seed*.8,board.y*.95+seed*.31);
	vec3 sample_wood=texture(wood,uv).rgb;
	float fibre=dot(sample_wood,vec3(.30,.55,.15));
	vec3 timber=stain.rgb*(.61+.90*fibre+.24*seed);
	float nail=0.;
	if(!round_staves && n.y>.65){
		vec2 delta=vec2((phase-.5)*pitch,abs(abs(board.y)-.413));
		nail=(1.-smoothstep(.009,.013+fwidth(board.y),length(delta)));
	}
	ALBEDO=mix(timber*.49,timber,seam);
	ALBEDO=mix(ALBEDO,vec3(.078,.088,.080),nail);
	ROUGHNESS=.91-.17*nail-.08*fibre;
	SPECULAR=.23;
}
