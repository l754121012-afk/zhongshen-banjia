shader_type spatial;
render_mode cull_disabled;
varying vec3 world;
uniform vec4 track_color:source_color=vec4(.67,.53,.38,1);
uniform vec4 herb:source_color=vec4(.34,.44,.28,1);
uniform vec4 scree:source_color=vec4(.51,.49,.43,1);
uniform vec4 clay:source_color=vec4(.70,.57,.42,1);
uniform vec4 chalk:source_color=vec4(.69,.66,.54,1);

float hash(vec2 id){vec3 p=fract(vec3(id.xyx)*vec3(.1031,.11369,.13787));p+=dot(p,p.yzx+19.19);return fract((p.x+p.y)*p.z);}
float noise2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+vec2(1,1)),f.x),f.y);}
void vertex(){world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 p=world.xz;
	float d=min(abs(UV.x),abs(UV.y));
	float broad=noise2(p*.066),med=noise2(p*.47),grain=noise2(p*5.4);
	float fade_detail=1.-smoothstep(38.,100.,length(VERTEX));
	float region=smoothstep(264.,316.,p.x)*(1.-smoothstep(472.,504.,p.x))+.89*smoothstep(1040.,1120.,p.x)*(1.-smoothstep(1300.,1356.,p.x));
	vec3 outside=mix(herb.rgb, scree.rgb,clamp(region*.77+broad*.29,0.,1.))*(.79+.32*broad+.13*med);
	outside=mix(outside,chalk.rgb,(.32+.44*region)*smoothstep(.43,.8,med+.14*broad));
	float edge=d+.65*(med-.5)+.39*(grain-.5)*fade_detail;
	float width=mix(4.4,3.25,step(abs(UV.y)+.12,abs(UV.x)));
	float is_road=1.-smoothstep(width-.7,width+.45,edge);
	float rut_offset=abs(d-(1.17+.12*sin(p.x*.29)+.10*(med-.5)));
	float rut=(1.-smoothstep(.12,.39,rut_offset))*(.46+.54*noise2(p*.89));
	vec3 road=mix(track_color.rgb,clay.rgb,med)*(.84+.24*broad+.08*grain*fade_detail);
	road*=1.-.30*rut;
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
	float rut_lip=1.-smoothstep(.025,.14,abs(rut_offset-.29));
	road+=track_color.rgb*(.10*rut_lip*bend*fade_detail);
	// Individually spaced worn limestone chips in the wheel ruts and verges.
	vec2 cell=p*2.6, id=floor(cell);
	vec2 o=vec2(hash(id),hash(id+31.))*.60+.2;
	float pebble=(1.-smoothstep(.08,.16,length((fract(cell)-o)*vec2(.85,1.7))))*step(.43,hash(id+4.))*fade_detail;
	ALBEDO=mix(outside,road,is_road)*(1.+.25*pebble+.09*(grain-.5)*fade_detail);
	ROUGHNESS=.96;SPECULAR=.08;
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
}
