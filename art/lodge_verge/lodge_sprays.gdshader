shader_type spatial;
render_mode cull_disabled,world_vertex_coords;

uniform sampler2D leaf_mask : repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D frond : repeat_disable,filter_linear_mipmap_anisotropic;
varying vec3 ink;
varying vec3 rest;
varying float shoulder;

void vertex() {
	ink = pow(COLOR.rgb,vec3(2.12));
	rest = VERTEX;
	shoulder = clamp(NORMAL.y,-1.,1.);
	float breeze = sin(TIME*1.29 - VERTEX.x*.42 - VERTEX.z*.27);
	float flutter = sin(TIME*3.08 + VERTEX.y*3.4+VERTEX.z*.71);
	VERTEX.xz += vec2(.82,.52)*(.028*breeze + .013*flutter);
	NORMAL = normalize(mix(NORMAL,vec3(0.,1.,0.),.17+.14*max(0.,shoulder)));
}

void fragment() {
	vec2 projection = rest.xz+rest.y*vec2(.48,-.67);
	vec3 leaf = texture(leaf_mask,projection*.96).rgb;
	vec2 groups = texture(leaf_mask,projection*.126+vec2(.31,.57)).rg;
	float plane = smoothstep(-.55,.86,shoulder);
	float tip = smoothstep(.39,.75,leaf.r*.78+groups.g*.22);
	float silver = tip*smoothstep(.24,.80,groups.r)*plane;
	float cavity = smoothstep(.22,.72,groups.r*.67+plane*.33);
	vec3 deep = ink*vec3(.49,.71,.82);
	vec3 sun = ink*vec3(1.35,1.35,.93);
	ALBEDO = mix(deep,sun,.25*plane+.45*tip+.30*cavity);
	ALBEDO += vec3(.072,.076,.043)*silver;
	ALBEDO*=mix(vec3(.78,.86,.90),vec3(1.10,1.065,.93),smoothstep(.18,.76,groups.g*.61+plane*.39));
	AO = .62+.38*max(cavity,plane*.64);
	BACKLIGHT = ALBEDO*(.16+.33*tip);
	ROUGHNESS = .89-.19*silver;
	SPECULAR = .26;
	float coverage = 1.;
	if (COLOR.a<.40) {
		vec3 shoot=texture(frond,UV).rgb;
		coverage=shoot.r;
		float silver_leaf=smoothstep(.30,.83,shoot.g);
		ALBEDO=mix(ink*vec3(.60,.92,.83),ink*vec3(1.29,1.31,1.11)+vec3(.037,.043,.030),silver_leaf);
		ALBEDO=mix(ALBEDO,vec3(.071,.061,.041),shoot.b*.68);
		BACKLIGHT=ALBEDO*.35;
	}
	ALPHA=coverage;
	ALPHA_SCISSOR_THRESHOLD=.33;
}
