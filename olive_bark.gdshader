shader_type spatial;
render_mode cull_disabled,diffuse_burley;
uniform sampler2D bark_scan:filter_linear_mipmap_anisotropic,repeat_enable;

void fragment(){
	vec3 fissure = texture(bark_scan,UV).rgb;
	float ridge = clamp(.48*fissure.r+.52*fissure.g,0.,1.);
	float silvery = smoothstep(.38,.84,ridge);
	vec3 heart = vec3(.056,.048,.037);
	vec3 cork = vec3(.24,.211,.162);
	vec3 sage = vec3(.31,.311,.253);
	ALBEDO = mix(mix(heart,cork,smoothstep(.09,.61,ridge)),sage,silvery*.70);
	ALBEDO *= .86 + .24*COLOR.r;
	AO = .69 + .31*fissure.g;
	ROUGHNESS = .72+.24*fissure.b;
	SPECULAR = .22;
}
