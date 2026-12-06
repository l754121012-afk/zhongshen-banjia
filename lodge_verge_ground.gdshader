shader_type spatial;
render_mode cull_disabled;
#include "res://road_soil.gdshaderinc"

uniform vec4 wheelbed : source_color = vec4(.49,.365,.251,1.);
uniform vec4 limestone : source_color = vec4(.86,.755,.58,1.);
uniform vec4 thyme : source_color = vec4(.22,.33,.16,1.);
uniform vec4 straw : source_color = vec4(.59,.62,.29,1.);
varying vec3 place;
vec2 scatter(vec2 cell) {
	vec3 p=fract(vec3(cell.xyx)*vec3(.1031,.1030,.0973));
	p+=dot(p,p.yzx+33.33);
	return fract((p.xx+p.yz)*p.zy);
}
void vertex(){place=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 p=place.xz;
	vec2 fine=texture(aggregate,p*.48).rg;
	vec2 rotated=vec2(p.x*.8-p.y*.6,p.y*.8+p.x*.6);
	float outcrop=texture(aggregate,rotated*.21+vec2(.13,.42)).b;
	float chalk=texture(aggregate,rotated*.031+vec2(.72,.36)).r;
	float broad=texture(aggregate,p*.083+vec2(.47,.11)).g;
	float lane=mix(1.5,-8.,smoothstep(5.,24.,p.x))+6.*smoothstep(29.,45.,p.x);
	float drive=mix(8.5,-7.4,smoothstep(2.,24.,p.x));
	float service=smoothstep(-2.,3.,p.x)*(1.-smoothstep(11.,17.,p.x));
	float d=min(abs(p.y-lane)+service*1.46,abs(p.y-drive)+.20+smoothstep(22.,33.,p.x)*8.);
	float yard=1.-smoothstep(0.,4.0,length((p-vec2(-4.,2.))*vec2(.83,.75))-5.);
	yard*=1.-smoothstep(-2.,7.,p.x)*.86;
	float shoulder_noise=(broad-.5)*2.0+.38*sin(p.x*1.4+p.y*.92)+.46*sin(p.x*.59-p.y*1.05);
	float verge=smoothstep(1.95,3.25,d+shoulder_noise+(fine.y-.5)*.62)*(1.-yard);
	float fork=smoothstep(1.2,2.25,abs(p.y-lane))*smoothstep(1.55,2.7,abs(p.y-drive));
	float wedge=smoothstep(1.,4.,p.x)*(1.-smoothstep(10.,13.,p.x));
	verge=max(verge,wedge*fork*smoothstep(.13,.55,broad+.15*sin(p.y*1.72)));
	float turn=clamp((p.x-2.)/22.,0.,1.);
	float slope=-15.9*6.*turn*(1.-turn)/22.;
	float cross_lane=(p.y-drive)*inversesqrt(1.+slope*slope);
	float rut_dist=abs(abs(cross_lane)-1.03);
	float track=(1.-smoothstep(.17,.45,rut_dist+(fine.y-.5)*.22))*(1.-yard*.28);
	vec3 stone=mix(wheelbed.rgb,limestone.rgb,clamp(.12+broad*.50+fine.r*.38,0.,1.));
	stone*=.82+.41*fine.r;
	float claybed=smoothstep(.22,.80,broad+(fine.g-.5)*.15);
	stone*=mix(vec3(.83,.74,.68),vec3(1.14,1.10,1.02),claybed);
	float lime_dust=smoothstep(.47,.75,.47*broad+.28*outcrop+.25*chalk);
	stone=mix(stone,limestone.rgb*(.66+.19*fine.r),lime_dust*.42);
	float groove=1.-smoothstep(.045,.18,abs(rut_dist-.24)+(fine.g-.5)*.08);
	vec3 compressed=mix(wheelbed.rgb*.74,limestone.rgb*.88,.42+fine.r*.17);
	stone=mix(stone,compressed*vec3(.71,.63,.56),track*.92);
	stone*=1.-.22*groove*track;
	// Loose chips accumulate outside the wheel-polished strips.
	vec2 grid=(p+vec2(.38*sin(p.y*.77),.22*sin(p.x*.43)))*2.68;
	vec2 cell=floor(grid);
	vec2 seed=scatter(cell);
	vec2 stone_uv=(fract(grid)-(.24+seed*.52))/vec2(.17,.12);
	float radius=length(stone_uv)+.18*stone_uv.x*stone_uv.y;
	float aa=clamp(fwidth(radius),.045,.58);
	float chips=(1.-smoothstep(.79-aa,1.+aa,radius));
	chips*=smoothstep(.34,.70,seed.y+claybed*.19)*(1.-track*.84)*(1.-verge*.70);
	vec3 flint=mix(wheelbed.rgb*.73,limestone.rgb*1.17,seed.x);
	float edge=smoothstep(-.68,.65,stone_uv.x*.63+stone_uv.y);
	stone=mix(stone,flint*mix(.61,1.15,edge),chips*.81);
	vec3 meadow=mix(thyme.rgb,straw.rgb,smoothstep(.20,.79,broad+.09*sin(p.y*.62)));
	// Chalk grassland breaks at the farm margin. Longer strokes describe the slope
	// from the moving camera while fine gravel recedes through its mip chain.
	float slope_band=.5+.5*sin(1.63*p.y+.31*p.x+3.9*chalk+1.7*broad);
	float dry_bank=smoothstep(.35,.77,.40*chalk+.27*outcrop+.25*slope_band+.17*smoothstep(.4,3.1,place.y));
	vec3 field_green=mix(vec3(.062,.113,.047),vec3(.219,.254,.096),clamp(.55*broad+.45*chalk,0.,1.));
	meadow=mix(meadow,field_green,.59);
	meadow=mix(meadow,vec3(.311,.260,.131),dry_bank*.59);
	float farm=smoothstep(7.,11.,p.x)*(1.-smoothstep(33.,39.,p.x));
	float vine_row=min(abs(p.y+14.),abs(p.y-13.));
	float row_body=(1.-smoothstep(.53,1.23,vine_row+.29*(outcrop-.5)))*farm;
	float furrow=1.-smoothstep(.085,.23,abs(vine_row-.90)+(outcrop-.5)*.17);
	meadow=mix(meadow,vec3(.156,.089,.043)*(.82+.39*fine.r),row_body*.87);
	meadow*=1.-furrow*farm*.143;
	meadow*=.89+.16*fine.g+.10*outcrop;
	stone=mix(stone,mix(meadow,wheelbed.rgb,.36),service*smoothstep(1.6,3.6,abs(cross_lane))*.83);
	float spine=1.-smoothstep(.24,.86,abs(cross_lane)+.14*sin(p.x*1.02));
	float patches=smoothstep(.23,.64,.47+.23*sin(p.x*.72+p.y*.36)+.20*sin(.54*p.x-.14*p.y)+.43*(broad-.5));
	float right_of_way=smoothstep(-.8,4.5,p.x)*(1.-smoothstep(27.,39.,p.x));
	float herbage=spine*patches*right_of_way*(1.-track)*(1.-.25*yard);
	vec3 crushed_grass=mix(vec3(.125,.123,.037),meadow,.47);
	stone=mix(stone,crushed_grass,smoothstep(.10,.78,herbage)*.87);
	RoadSoil soil=sample_road_soil(p,track*(1.-smoothstep(26.,40.,p.x)));
	stone=mix(stone,soil.dust,.36);
	meadow=mix(meadow,soil.turf,.39);
	// The village apron gives way to the real road mask. All three terrain
	// chunks carry the same two lane offsets and the same driveable-yard weight.
	vec3 field=vineyard_trail(UV,UV2,soil);
	ALBEDO=mix(mix(stone,meadow,verge),field,smoothstep(26.,40.,p.x));
	float grit=fine.r*(1.-verge)*.016;
	vec3 n=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
	vec3 grad=cross(dFdy(VERTEX),n)*dFdx(grit)+cross(n,dFdx(VERTEX))*dFdy(grit);
	float denom=abs(dot(dFdx(VERTEX),cross(dFdy(VERTEX),n)));
	NORMAL=normalize(NORMAL-grad/max(denom,.00001)*(1.-smoothstep(22.,40.,p.x)));
	ROUGHNESS=.90+.07*verge;
}
