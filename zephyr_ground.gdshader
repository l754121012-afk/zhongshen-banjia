shader_type spatial;
render_mode cull_disabled;
#include "res://road_soil.gdshaderinc"
varying vec3 p;
float hash(vec2 a){return fract(sin(dot(a,vec2(127.1,311.7)))*43758.545);}
float noise2(vec2 a){vec2 i=floor(a),f=fract(a);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);}
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	float mottled=noise2(p.xz*.72);float grit=noise2(p.xz*9.);
	float wear=UV.x;
	vec2 row=p.xz*vec2(1.30,2.05);
	row.x+=.47*mod(floor(row.y),2.0)+.12*(mottled-.5);
	vec2 cell=fract(row);
	float edge=min(min(cell.x,1.-cell.x),min(cell.y,1.-cell.y));
	float stone=smoothstep(.025,.115,edge)*(.85+.22*hash(floor(row)));
	float pattern=mix(1.,.80+.31*stone,wear*(.35+.65*noise2(p.xz*.22))*(1.-smoothstep(.05,.18,fwidth(row.x))));
	RoadSoil soil=sample_road_soil(p.xz,0.);
	vec3 field=mix(soil.turf,soil.dust,wear);
	ALBEDO=mix(COLOR.rgb,field,.58)*(.85+.22*mottled+.08*grit)*pattern;
	ROUGHNESS=.93;
	// The stone working floor was laid against the tower and the bakery.
	// Wear under the hoist pales the slab rather than painting over its seams.
	vec2 court=p.xz-vec2(95.1,-7.0);
	if (abs(court.x)<7. && abs(court.y)<9.) {
		float margin=max(abs(court.x)-5.7,abs(court.y)-7.6);
		float floor_weight=1.-smoothstep(-.48,.65,margin+(mottled-.5)*.68);
		vec2 course=p.zx/vec2(1.17,.74);
		course.x+=.5*mod(floor(course.y),2.);
		vec2 joint=(.5-abs(fract(course)-.5))*vec2(1.17,.74);
		float gap=min(joint.x,joint.y)+(grit-.5)*.022;
		float face=smoothstep(.008,.031+fwidth(gap),gap);
		float rake=hash(floor(course)+vec2(7.,2.));
		vec3 slab=mix(vec3(.221,.203,.169),vec3(.349,.323,.255),.52*rake+.48*mottled);
		float flour_dust=1.-smoothstep(.12,2.2,length((p.xz-vec2(94.75,-4.73))*vec2(1.,.75))+(mottled-.5)*1.35);
		slab=mix(slab,vec3(.52,.45,.329),flour_dust*.62);
		float lip=1.-smoothstep(.02,.064,gap);
		// The shop bay is laid in smaller clay pavers over a drained apron.
		// The working centre is worn smooth where the lifted sacks swing.
		vec3 laid=mix(slab*.63,slab*(1.+.11*lip),face);
		vec2 work=p.xz-vec2(94.95,-14.15);
		float bay=1.-smoothstep(-.10,.20,max(abs(work.x)-2.48,abs(work.y)-3.35)+(mottled-.5)*.23);
		vec2 bricks=(p.zx+vec2(.124,.321))/vec2(.56,.286);
		bricks.x+=.5*mod(floor(bricks.y),2.);
		vec2 edges=(.5-abs(fract(bricks)-.5))*vec2(.56,.286);
		float cut=min(edges.x,edges.y)+(grit-.5)*.020;
		float aa=min(fwidth(cut),.04);
		float brickface=smoothstep(.007-aa,.021+aa,cut);
		vec3 brick=mix(vec3(.18,.109,.076),vec3(.313,.207,.147),.42*mottled+.58*hash(floor(bricks)));
		laid=mix(laid,mix(vec3(.163,.146,.125),brick,brickface),bay);
		vec3 scan=texture(aggregate,p.xz*.46).rgb;
		float mineral=dot(scan,vec3(.30,.54,.16));
		laid*=.86+.34*mineral;
		float seam=mix(face,brickface,bay);
		float height=.007*seam+.010*mineral;
		vec3 normal=normalize(NORMAL);
		vec3 dposx=dFdx(VERTEX),dposy=dFdy(VERTEX);
		vec3 ax=cross(normal,dposy),ay=cross(dposx,normal);
		float det=dot(dposx,ax);
		if(abs(det)>.000001){
			vec3 relief=sign(det)*(dFdx(height)*ax+dFdy(height)*ay);
			NORMAL=normalize(normal*abs(det)-relief*floor_weight);
		}
		ALBEDO=mix(ALBEDO,laid*(.94+.10*grit),floor_weight);
		ROUGHNESS=mix(ROUGHNESS,.84+.10*(1.-face),floor_weight);
	}
}