shader_type spatial;
render_mode cull_disabled;
#include "res://road_soil.gdshaderinc"
#include "res://bell_field_surface.gdshaderinc"
varying vec3 world;
varying float ground_rise;
uniform sampler2D shore_beds : source_color, repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D limestone_scan : repeat_enable, filter_linear_mipmap_anisotropic;
uniform vec4 grove_sites[8];
float woodland_cover(float x,float lateral,float irregular) {
	float coverage=0.;
	for(int i=0;i<8;i++) {
		vec4 patch=grove_sites[i];
		float t=(x-patch.x)/max(1.,patch.z);
		if(abs(t)<1.04) {
			float band=(lateral-patch.y-9.*sin(t*5.))/max(1.,patch.w);
			float cushion=1.-smoothstep(.67,1.08,t*t+band*band+irregular*.13);
			float opening=smoothstep(-.79,-.20,sin(t*8.-band*4.)+.54*cos(band*7.));
			coverage=max(coverage,cushion*opening);
		}
	}
	return coverage;
}
uniform vec4 track_color:source_color=vec4(.67,.53,.38,1);
uniform vec4 herb:source_color=vec4(.34,.44,.28,1);
uniform vec4 scree:source_color=vec4(.51,.49,.43,1);
uniform vec4 clay:source_color=vec4(.70,.57,.42,1);
uniform vec4 chalk:source_color=vec4(.69,.66,.54,1);

float hash(vec2 id){vec3 p=fract(vec3(id.xyx)*vec3(.1031,.11369,.13787));p+=dot(p,p.yzx+19.19);return fract((p.x+p.y)*p.z);}
float noise2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
float path_distance(vec2 p,vec2 a,vec2 b) {
	vec2 axis=b-a;
	return length(p-a-axis*clamp(dot(p-a,axis)/dot(axis,axis),0.,1.));
}
void vertex(){ground_rise=NORMAL.y;world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 p=world.xz;
	float d=min(abs(UV.x),abs(UV.y));
	float broad=noise2(p*.066),med=noise2(p*.47),grain=noise2(p*5.4);
	float fade_detail=1.-smoothstep(38.,100.,length(VERTEX));
	float region=smoothstep(264.,316.,p.x)*(1.-smoothstep(472.,504.,p.x))+.89*smoothstep(1040.,1120.,p.x)*(1.-smoothstep(1300.,1356.,p.x));
	vec3 outside=mix(herb.rgb, scree.rgb,clamp(region*.77+broad*.29,0.,1.))*(.79+.32*broad+.13*med);
	outside=mix(outside,chalk.rgb,(.32+.44*region)*smoothstep(.43,.8,med+.14*broad));
	if(d>24.) {
		float grove=woodland_cover(p.x,UV.x,broad-.5)*smoothstep(24.,31.,d);
		outside=mix(outside,outside*vec3(.50,.67,.47),grove*.83);
	}
	float vergebreak = noise2(vec2(p.x * .22, d * 1.8));
	float edge = d + 1.13 * (med - .5) + .57 * (vergebreak - .5) + .24 * (grain - .5) * fade_detail;
	float width=mix(4.4,3.25,step(abs(UV.y)+.12,abs(UV.x)));
	// The compacted orchard pull-off opens only on the uphill shoulder.
	float pull_off=smoothstep(238.,245.,p.x)*(1.-smoothstep(252.,261.,p.x));
	width+=3.05*pull_off*smoothstep(2.,4.,UV.x);
	float mill_bay=smoothstep(395.,424.,p.x)*(1.-smoothstep(438.,465.,p.x));
	float bay_lane=-2.-7.*mill_bay;
	float bay_side=abs(UV.x-bay_lane);
	float bay_track=(1.-smoothstep(2.0,3.5,bay_side+.47*(med-.5)))*smoothstep(.01,.3,mill_bay);
	float is_road=max(1.-smoothstep(width-.7,width+.45,edge),bay_track);
	float orchard_turn=smoothstep(75.,105.,p.x)*(1.-smoothstep(131.,151.,p.x));
	float spring_turn=smoothstep(389.,420.,p.x)*(1.-smoothstep(442.,466.,p.x));
	float drift=.48*(orchard_turn-spring_turn);
	float rolling=min(abs(UV.x-drift),abs(UV.y-drift));
	rolling=mix(rolling,bay_side,bay_track);
	float rut_offset=abs(rolling-(1.17+.09*sin(p.x*.29)+.18*(med-.5)));
	float rut=(1.-smoothstep(.16,.48,rut_offset))*(.53+.47*noise2(p*.89));
	// Local vehicles split into two wheel lanes. The player can still read the original downhill rut.
	float two_way=smoothstep(144.,176.,p.x)*(1.-smoothstep(360.,392.,p.x));
	float pair=abs(abs(abs(UV.x)-2.75)-.78);
	float haul=(1.-smoothstep(.08,.39,pair+.12*(med-.5)))*two_way;
	float pull_axis=2.75+3.4*pull_off;
	float pull_rut=(1.-smoothstep(.14,.46,abs(abs(UV.x-pull_axis)-1.02)))*pull_off;
	rut=max(rut*(1.-.50*two_way),max(haul*.72,pull_rut*.94));
	vec3 road=mix(track_color.rgb,clay.rgb,med)*(.84+.24*broad+.08*grain*fade_detail);
	RoadSoil soil=sample_road_soil(p,rut);
	road=mix(soil.dust,road,.16)* (1.-(.10+.16*max(orchard_turn,spring_turn))*rut);
	// The loose center crown drains into damp compacted tracks. Sheltered shoulders
	// collect coarser angular gravel instead of carrying the same texture to the field.
	float signed_lane = abs(UV.x) <= abs(UV.y) ? UV.x : UV.y;
	float shoulder = smoothstep(width - 1.15, width + .03, edge);
	float centre = (1. - smoothstep(.19, .99, rolling)) * (.35 + .65 * broad);
	float tyre_clay = rut * (.56 + .44 * soil.seedbed);
	vec3 clay_cut = mix(vec3(.208,.122,.071), vec3(.346,.220,.128), broad);
	road = mix(road, clay_cut, tyre_clay * .63);
	road += vec3(.115,.098,.066) * centre;
	vec3 gravel = mix(vec3(.162,.139,.103), vec3(.48,.431,.320), smoothstep(.22,.74,soil.fine_height));
	road = mix(road, gravel, shoulder * (.53 + .23 * med));
	float crop=smoothstep(width-.34,width+2.4,edge);
	outside=mix(outside,soil.turf,(.66-region*.28)*crop);
	road=mix(road,herb.rgb,(1.-smoothstep(.22,.85,d))*(.07+.24*broad));
	// Exposed limestone shelves follow the cut bank, with a pale lip above a
	// darker seam. Keep the driving surface quiet through the centre of the bend.
	float bend = max(1.-smoothstep(18.,57.,abs(p.x-120.)),1.-smoothstep(20.,58.,abs(p.x-431.)));
	float shelf = bend*smoothstep(3.7,6.5,d)*(1.-smoothstep(10.,20.,d));
	float bedding = fract(world.y*.92+p.x*.065+broad*.64+med*.17);
	float worn = smoothstep(.29,.64,noise2(vec2(p.x*.18,p.y*.48)));
	vec3 stone = mix(scree.rgb,chalk.rgb,.47+.32*med);
	stone *= .83+.19*smoothstep(.05,.22,bedding)+.15*smoothstep(.80,.97,bedding);
	outside=mix(outside,stone,shelf*worn*.88);
	float orchard=(1.-smoothstep(23.,53.,abs(p.x-120.)))*smoothstep(5.,8.4,UV.x);
	float olive_row=abs(fract((UV.x-9.3)*.24+.08*sin(p.x*.32))-.5);
	outside=mix(outside,mix(vec3(.102,.131,.050),vec3(.205,.154,.078),smoothstep(.24,.47,olive_row)),orchard*.68);
	// Dry south-facing banks and moist gullies occupy contiguous patches.
	float drainage = noise2(p*.022+vec2(17.,3.))*.77 + med*.12 + broad*.11;
	vec3 thyme = mix(vec3(.068,.116,.038),vec3(.173,.241,.060),smoothstep(.22,.68,drainage));
	vec3 hay = mix(vec3(.26,.234,.079),vec3(.39,.337,.143),med);
	vec3 meadow=mix(thyme,hay,smoothstep(.39,.65,drainage+.08*sin(world.y*.15)));
	outside=mix(outside,meadow,(1.-shelf*worn*.87)*smoothstep(4.,8.,d)*.69);
	outside=mix(outside,soil.turf,smoothstep(5.2,11.,d)*(.64-.35*shelf*worn));
	outside=bell_field_cover(outside,p,UV,soil,broad);
	float ravine=(1.-smoothstep(21.,48.,abs(p.x-431.)))*smoothstep(6.,10.,-UV.x);
	float bed=1.-smoothstep(.65,2.75,abs(-UV.x-20.1+.93*sin(p.x*.31)));
	outside=mix(outside,vec3(.062,.115,.106)*(.69+.64*med),ravine*bed*.84);
	float rut_lip=1.-smoothstep(.025,.14,abs(rut_offset-.29));
	road+=track_color.rgb*(.10*rut_lip*bend*fade_detail);
	// Individually spaced worn limestone chips in the wheel ruts and verges.
	vec2 cell=p*2.6, id=floor(cell);
	vec2 o=vec2(hash(id),hash(id+31.))*.60+.2;
	float pebble=(1.-smoothstep(.08,.16,length((fract(cell)-o)*vec2(.85,1.7))))*step(.43,hash(id+4.))*fade_detail;
	if (p.x>242. && p.x<258. && UV.x>4. && UV.x<25.) {
		vec2 foot=vec2(p.x,UV.x);
		vec2 latch=vec2(253.,9.85);
		float trail=min(path_distance(foot,vec2(248.,5.05),vec2(253.,8.2)),path_distance(foot,vec2(253.,8.2),vec2(253.,12.15)));
		trail=min(trail,path_distance(foot,vec2(253.,12.15),vec2(247.,14.)));
		trail=min(trail,path_distance(foot,vec2(247.,14.),vec2(247.,22.)));
		float bare=1.-smoothstep(.28,.97,trail+.52*(med-.5)+.23*(grain-.5));
		float threshold=1.-smoothstep(.6,1.28,length((foot-latch)*vec2(.67,1.)));
		outside=mix(outside,soil.dust*(.80+.14*med),max(bare*.88,threshold*.77));
	}
	ALBEDO=mix(outside,road,is_road)*(1.+.25*pebble+.09*(grain-.5)*fade_detail);
	// Courses laid by the quarry continue under the dirt. Only weathered patches
	// of the paving break through, then grow into the wider stone road at the wharf.
	float quarry = smoothstep(259.,310.,p.x) * (1.-smoothstep(447.,494.,p.x));
	float wharf = smoothstep(1492.,1564.,p.x);
	float paving_extent = max(quarry * .82, wharf);
	vec3 road_chalk=texture(limestone_scan,p*.47).rgb;
	vec2 course_pos = vec2(p.x + signed_lane * .22 + .10*sin(p.x*.45+signed_lane*1.7), signed_lane+(broad-.5)*.23) / vec2(1.32,.75);
	float row_id = floor(course_pos.y);
	course_pos.x += .51 * mod(row_id,2.) + .41 * hash(vec2(row_id,-4.));
	vec2 stone_id = floor(course_pos);
	vec2 stone_edges = (.5 - abs(fract(course_pos)-.5)) * vec2(1.15,.71);
	float seam = min(stone_edges.x,stone_edges.y) + (grain-.5)*.063 + (road_chalk.b-.5)*.033;
	float face = smoothstep(.011,.052+fwidth(seam),seam);
	float reveal = smoothstep(.31,.78,.59*broad+.28*med+.13*soil.fine_height+.25*wharf);
	// At the port the wet quay apron and dry cart lane meet along a run of gutters.
	float quay_side = smoothstep(1507.,1534.,p.x)*(1.-smoothstep(1573.,1583.,p.x));
	float jetty = quay_side*smoothstep(2.6,5.8,signed_lane)*(1.-smoothstep(22.,30.,signed_lane));
	float gutter = 1.-smoothstep(.26,.41,abs(signed_lane-4.85-.10*sin(p.x*.29)));
	float paving_weight = max(is_road * paving_extent * reveal,jetty*(.86+.14*reveal));
	vec3 flagstone = mix(vec3(.231,.207,.157),vec3(.49,.439,.322),hash(stone_id+12.));
	flagstone *= (.83 + .14*med + .15*soil.fine_height) * (.77+.32*road_chalk.b+.14*road_chalk.g);
	vec3 paved = mix(mix(vec3(.152,.132,.093),soil.dust,.47*broad),flagstone,face);
	ALBEDO = mix(ALBEDO, paved*mix(vec3(1.),vec3(.72,.79,.78),jetty*.74+gutter*.23*quay_side), paving_weight);
	float relief = is_road * (soil.fine_height * .030 + shoulder*pebble*.035 - tyre_clay*.084 + centre*.035);
	relief = mix(relief, .026 * face + .012*soil.fine_height+.027*road_chalk.r, paving_weight);
	vec3 dx = dFdx(VERTEX), dy = dFdy(VERTEX);
	vec3 slope_x = cross(dy,NORMAL), slope_y = cross(NORMAL,dx);
	float area = dot(dx,slope_x);
	NORMAL = normalize(NORMAL - sign(area) * (slope_x*dFdx(relief) + slope_y*dFdy(relief)) / max(abs(area),.00001) * fade_detail);
	ROUGHNESS=mix(.97,.76,is_road*tyre_clay+paving_weight*.32);SPECULAR=.16;
	// The cart track meets the quay's limestone apron. Only this area uses
	// laid stone; the worn, chipped edge dissolves into the existing road.
	vec2 apron=p-vec2(1584.,3.2);
	if (abs(apron.x)<15. && abs(apron.y)<9.) {
		float border=max(abs(apron.x)-11.,abs(apron.y)-5.8);
		float paving=1.-smoothstep(-.75,.8,border+(med-.5)*2.2);
		vec2 course=vec2(apron.x/1.55,apron.y/.81);
		course.x+=.5*mod(floor(course.y),2.);
		vec2 id=floor(course);
		vec2 edge=abs(fract(course)-.5);
		vec2 seam=(.5-edge)*vec2(1.55,.81);
		float gap=min(seam.x,seam.y)+(grain-.5)*.021;
		float joint=smoothstep(.009,.039+fwidth(gap),gap);
		float lip=smoothstep(.025,.072,gap)*(1.-smoothstep(.074,.13,gap));
		float damp=smoothstep(1.8,6.5,apron.y+med*1.45);
		vec3 face=mix(vec3(.295,.244,.175),vec3(.49,.41,.303),hash(id+7.1));
		face=mix(face,vec3(.19,.235,.219),damp*.56);
		face*=.91+.12*grain+.09*med;
		vec3 flags=mix(face*.52,face*(1.+lip*.09),joint);
		ALBEDO=mix(ALBEDO,flags,paving);
		ROUGHNESS=mix(ROUGHNESS,mix(.89,.53,damp*joint),paving);
		SPECULAR=mix(SPECULAR,.29,paving);
	}
	// The footway follows the salt exchange around the landward edge of the
	// cart road. The central drain and the lime pavement read as one street.
	if (p.x>1540. && p.x<1615. && p.y<-.8 && p.y> -20.) {
		float length_mask=smoothstep(1540.,1551.,p.x)*(1.-smoothstep(1603.,1613.,p.x));
		float verge=-3.5+.35*sin((p.x-1575.)*.09);
		float apron=length_mask*(1.-smoothstep(verge-.12,verge+.12,p.y))*smoothstep(-19.,-14.,p.y);
		vec2 stones=vec2(p.x/1.03,p.y/.55);
		stones.x+=.49*mod(floor(stones.y),2.);
		vec2 local=(.5-abs(fract(stones)-.5))*vec2(1.03,.55);
		float chip=texture(limestone_scan,p*.82).r;
		float edge=min(local.x,local.y)+.051*(chip-.48);
		float seam=smoothstep(.003,.024+fwidth(edge),edge);
		float tile=hash(floor(stones));
		float splash=1.-smoothstep(.07,.39,abs(p.y-verge+.48)+.20*(med-.48));
		vec3 limestone=mix(vec3(.245,.213,.160),vec3(.394,.359,.271),tile)*(.68+.18*med+.12*grain+.53*chip);
		vec3 flag=mix(limestone*.71,limestone,seam);
		flag=mix(flag,flag*vec3(.60,.71,.72),splash*.82);
		ALBEDO=mix(ALBEDO,flag,apron);
		ROUGHNESS=mix(ROUGHNESS,.94-.32*splash,apron);
	}

	// Weathered cliff faces and a continuous wet stone line on the tidal coast.
	float bank=smoothstep(-34.,-10.,UV2.x)*(1.-smoothstep(7.,17.,UV2.x));
	vec3 cut=mix(vec3(.28,.225,.15),vec3(.59,.52,.37),broad*.65+.25*med);
	float ledge=smoothstep(.58,.83,fract(world.y*.28+.09*sin(p.x*.13)));
	vec2 cliff_uv=vec2((p.x+p.y*.56)*.054,world.y*.090);
	vec3 tidal_beds=texture(shore_beds,cliff_uv).rgb;
	float bed_tone=dot(tidal_beds,vec3(.28,.56,.16));
	// Warm caps and cool broken bedding remain distinct at planning distance.
	vec2 strata=vec2(p.x*.047,world.y*.11+p.x*.012);
	float bed_joint=noise2(strata)+.34*noise2(strata*2.7);
	cut=mix(vec3(.20,.205,.222),vec3(.55,.423,.289),smoothstep(.33,.92,bed_joint));
	cut=mix(cut,vec3(.326,.38,.345),.28*(1.-smoothstep(2.,13.,world.y)));
	cut*=.72+.56*clamp(bed_tone*2.5,0.,1.)+.14*ledge;

	float stone_face=(1.-smoothstep(.58,.90,ground_rise))*smoothstep(-95.,-27.,UV2.x);
	ALBEDO=mix(ALBEDO,cut,max(bank,stone_face)*(1.-is_road));
	float orchard_belt=smoothstep(32.,76.,p.x)*(1.-smoothstep(268.,345.,p.x));
	float plots=smoothstep(6.,14.,abs(UV.x))*(1.-smoothstep(47.,74.,abs(UV.x)));
	vec3 stubble=mix(vec3(.30,.195,.069),vec3(.58,.423,.14),broad*.75+.17*med);
	ALBEDO=mix(ALBEDO,stubble,orchard_belt*plots*.66*(1.-is_road));
	float headland=smoothstep(1010.,1070.,p.x)*(1.-smoothstep(1240.,1320.,p.x));
	float ribs=smoothstep(8.,18.,abs(UV.x))*(1.-smoothstep(64.,106.,abs(UV.x)));
	ALBEDO=mix(ALBEDO,cut*.87,headland*ribs*.67*(1.-is_road));

	// The crushed limestone running surface stays readable beyond the wheel-rut LOD.
	float road_bench=(1.-smoothstep(width+.15,width+1.82,edge))*(1.-wharf);
	vec3 warm_gravel=mix(vec3(.38,.27,.165),vec3(.65,.535,.35),.64+.28*broad);
	float wagon_tracks=rut*(.10+.15*fade_detail);
	ALBEDO=mix(ALBEDO,warm_gravel*(1.-wagon_tracks),road_bench*(.48+.42*(1.-fade_detail)));
	float wash=smoothstep(1210.,1231.,p.x)*(1.-smoothstep(1272.,1290.,p.x))*smoothstep(-70.,-18.,UV.y)*(1.-smoothstep(86.,144.,UV.y))*step(-140.,UV2.x);
	ALBEDO=mix(ALBEDO,mix(cut,vec3(.19,.22,.20),.36),wash);
	float cliff_fill=stone_face*(1.-is_road);
	EMISSION=ALBEDO*vec3(.070,.074,.092)+cliff_fill*vec3(.065,.075,.100);
}