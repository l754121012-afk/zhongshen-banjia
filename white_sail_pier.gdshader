shader_type spatial;
uniform sampler2D timber : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
varying vec3 plank;
varying float stock;
void vertex(){
	plank=VERTEX;
	stock=fract(sin(MODEL_MATRIX[3].x*.87)*4397.);
}
void fragment(){
	float along=plank.z+.5;
	float across=plank.x+.5;
	vec2 uv=vec2(along*2.16+stock,(floor(stock*15.)+.08+.84*across)/16.);
	vec3 grain=texture(timber,uv).rgb;
	float variation=clamp(.20+1.6*grain.r,0.,1.);
	vec3 oak=mix(vec3(.159,.087,.047),vec3(.42,.283,.176),variation);
	float salt=smoothstep(.15,.96,across)*smoothstep(.23,.78,along+.22*sin(stock*19.));
	oak=mix(oak,vec3(.299,.261,.213),.30*salt);
	float rim=smoothstep(.465,.499,abs(plank.x));
	vec2 nail=vec2((abs(plank.x)-.302)*.63,(abs(plank.z)-.407)*8.6);
	float stud=1.-smoothstep(.020,.031+min(.018,fwidth(nail.y)),length(nail));
	ALBEDO=mix(oak*(1.-.19*rim),vec3(.094,.082,.069),stud);
	ROUGHNESS=.77+.08*salt-.19*stud;
	METALLIC=stud*.48;
}
