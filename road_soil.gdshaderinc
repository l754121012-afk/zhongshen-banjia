/* Crushed limestone, clay and thyme shared by the four daytime routes.
   World coordinates are in metres. The caller provides its road shape and wheel marks. */
uniform sampler2D aggregate : repeat_enable, filter_linear_mipmap_anisotropic;

uniform sampler2D hillside_scrub : repeat_enable, filter_linear_mipmap_anisotropic;

struct RoadSoil {
	vec3 dust;
	vec3 turf;
	float fine_height;
	float seedbed;
};

RoadSoil sample_road_soil(vec2 p, float wheelpolish) {
	vec2 turning = mat2(vec2(.8,.6),vec2(-.6,.8)) * p;
	vec3 fine = texture(aggregate, turning*.48).rgb;
	vec3 bed = texture(aggregate, p*.082+vec2(.47,.11)).rgb;
	vec3 sweep = texture(aggregate, turning*.026+vec2(.13,.42)).rgb;
	float chalk_fraction = smoothstep(.26,.74,.53*bed.g+.31*sweep.r+.16*fine.b);
	float grains = smoothstep(.36,.82,fine.r);
	vec3 loam = mix(vec3(.224,.143,.077),vec3(.414,.310,.186),chalk_fraction);
	vec3 sand = mix(loam,vec3(.581,.482,.335),(.19+.20*chalk_fraction)*grains);
	// Where tyres press the grit into the soil the loose, light flakes disappear.
	sand = mix(sand,sand*vec3(.74,.72,.67),wheelpolish*(.56+.37*bed.b));
	float growth = smoothstep(.25,.74,.52*bed.b+.38*sweep.g+.10*grains);
	vec3 turf = mix(vec3(.105,.146,.057),vec3(.256,.291,.111),growth);
	float dry_tips = smoothstep(.52,.74,.68*sweep.r+.32*bed.r);
	turf = mix(turf,vec3(.314,.296,.144),dry_tips*.59);
	// A measured, continuous layer of grass, exposed grit and pale dry stems.
	// Rotate the second octave to keep a repeated patch out of a driving shot.
	vec3 cover=texture(hillside_scrub,turning*.088).rgb;
	vec3 other=texture(hillside_scrub,vec2(p.y,-p.x)*.039+vec2(.31,.17)).rgb;
	float growth_mask=smoothstep(.26,.76,.76*cover.r+.24*other.r);
	float nest=smoothstep(.18,.66,.69*cover.g+.31*other.g);
	vec3 scrub=mix(vec3(.072,.133,.049),vec3(.277,.327,.108),nest);
	vec3 seeds=mix(vec3(.226,.168,.094),vec3(.422,.348,.201),nest);
	turf=mix(turf,mix(seeds,scrub,growth_mask),.79)*(.85+.28*cover.b);
	sand*=.94+.12*mix(cover.g,other.g,.34);
	RoadSoil soil;
	soil.dust=sand*(.92+.12*grains);
	soil.turf=turf*(.93+.14*bed.g);
	soil.fine_height=fine.r;
	soil.seedbed=bed.b;
	return soil;
}

vec3 vineyard_trail(vec2 lanes, vec2 road_mask, RoadSoil soil) {
	float nearest=min(abs(lanes.x),abs(lanes.y));
	float polished=(1.-smoothstep(.15,.42,abs(nearest-1.13)))*(.56+.44*soil.seedbed);
	float side=road_mask.x+(soil.seedbed-.5)*.82;
	float covered=max(road_mask.y*.86,1.-smoothstep(1.82,3.18,side));
	vec3 clay=mix(soil.dust,vec3(.368,.270,.158),.16);
	return mix(soil.turf,clay*(1.-.19*polished),covered);
}
