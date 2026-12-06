shader_type spatial;
uniform bool mirror_on=false;
uniform vec2 mirror_source;
uniform vec3 mirror_rock;
uniform float mirror_cast=1.;
uniform vec3 pilot_0;
uniform vec3 pilot_1;
uniform vec3 pilot_2;
uniform vec3 pilot_3;
uniform vec2 vessel=vec2(0.0);
uniform float echo_radius=-10.;
uniform vec4 tug_trace=vec4(0.0);
uniform vec4 cargo_trace=vec4(0.0);
uniform bool shore_lights=false;
uniform vec4 kiln_edge;
uniform vec2 quay_edge;
uniform vec3 quay_wicks;
varying vec2 sea;
float hash(vec2 p){return fract(sin(dot(p,vec2(127.1,311.7)))*43758.55);}
float noise2(vec2 p){vec2 i=floor(p),f=fract(p);f=f*f*(3.-2.*f);return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);}
float wave(vec2 p,float t){return .52*sin(p.y*1.72+p.x*.43+4.3*noise2(p*.27+vec2(0.,t*.12))+t*.64)+.3*sin(p.y*2.92-p.x*1.2+2.6*noise2(p*.45)+t*.83)+.18*noise2(p*2.);}
float trail(vec2 p,vec4 craft,float t){
	vec2 dir=vec2(cos(craft.z),sin(craft.z));
	vec2 delta=p-craft.xy;
	float aft=-dot(delta,dir)-1.9;
	float side=abs(dot(delta,vec2(-dir.y,dir.x)));
	float envelope=smoothstep(0.,1.3,aft)*(1.-smoothstep(2.,11.,aft));
	float edge=abs(side-(.67+aft*.25+.11*sin(aft*1.9-t*2.)));
		float arm=exp(-edge*edge*6.)+.42*exp(-pow((edge-.41)*3.5,2.));
	float crest=.34+.66*smoothstep(-.22,.72,sin(3.7*aft+side+t*2.1+noise2(p*.89)*2.));
	return arm*envelope*crest*(.49+.51*noise2(p*1.7+t*.15))*craft.w;
}
float pilot_reflection(vec2 point, vec3 lamp, vec2 eye, float time){
	vec2 toward=normalize(eye-lamp.xy+vec2(.0001));
	vec2 delta=point-lamp.xy;
	float down=dot(delta,toward);
	float across=dot(delta,vec2(-toward.y,toward.x));
	float bend=.13*sin(down*7.+time*1.4)+.07*sin(down*13.-time*.91);
	float width=.19+.22*smoothstep(0.,4.5,down);
	float streak=exp(-pow((across+bend)/width,2.));
	float facets=noise2(point*vec2(1.3,1.8)+vec2(time*.12,0.));
	float slivers=.17+.83*smoothstep(.09,.71,sin(down*14.+across*3.+3.2*facets-time*1.2));
	float caustic=exp(-dot(delta,delta)*2.7)*(.27+.73*facets);
	return lamp.z*(streak*slivers*smoothstep(-.3,.12,down)*(1.-smoothstep(.4,4.5,down))+.31*caustic);
}
float silk(vec2 p,float t){
	// Small cross-sea capillaries break the highlights into short horizontal facets.
	return sin(p.y*4.9+p.x*.81+1.1*sin(p.x*1.3+p.y*.81-t*.46)+t*.92);
}
void vertex(){sea=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
float broken_light(vec2 p, vec2 source, vec2 eye, float spread, float reach, float t){
	vec2 forward=normalize(eye-source+vec2(.0001));
	vec2 delta=p-source;
	float along=dot(delta,forward);
	float side=dot(delta,vec2(-forward.y,forward.x));
	float width=spread*(.52+.65*smoothstep(0.,reach,along));
	float bend=.16*sin(along*2.8-t*1.25)+.08*sin(along*5.7+t*.9);
	float profile=exp(-pow((side+bend)/width,2.));
	float chop=noise2(vec2(side*1.9+t*.21,along*.85-t*.19));
	float ripple=sin(along*8.3+side*1.7+4.2*chop+1.5*sin(along*1.4-t*.94)-t*1.6);
	float broken=mix(.26,1.,smoothstep(.22,.72,chop));
	return profile*smoothstep(-.4,.23,along)*(1.-smoothstep(.4,reach,along))*(.07+.93*broken*smoothstep(.2,.75,ripple));
}
void fragment(){
	float t=TIME;vec2 p=sea;float h=wave(p,t);
	float dx=wave(p+vec2(.12,0.),t)-h;float dy=wave(p+vec2(0.,.12),t)-h;
	NORMAL=normalize((VIEW_MATRIX*vec4(normalize(vec3(-dx*.42,1.,-dy*.42)),0.)).xyz);
	float lane=exp(-abs(p.x-13.-3.*sin(p.y*.13))*.14);
	float shimmer=smoothstep(.53,.82,h)*smoothstep(.33,.78,noise2(p*.84))* (.13+.79*lane);
	if(shore_lights)shimmer*=.32;
	float d=distance(p,vessel);float echo=exp(-abs(d-echo_radius)*2.9)*(1.-smoothstep(23.,33.,echo_radius));
	ALBEDO=mix(vec3(.012,.032,.062),vec3(.027,.078,.100),noise2(p*.085))+vec3(.17,.21,.21)*shimmer;
	EMISSION=vec3(.025,.10,.09)*echo+vec3(.18,.14,.11)*shimmer;
	float foam=trail(p,tug_trace,t)+trail(p,cargo_trace,t);
	ALBEDO+=vec3(.08,.16,.15)*foam;
	EMISSION+=vec3(.086,.16,.157)*foam;
		vec2 eye=INV_VIEW_MATRIX[3].xz;
	vec3 sight=normalize(INV_VIEW_MATRIX[3].xyz-vec3(p.x,-.56,p.y));
	float grazing=pow(1.-max(sight.y,0.),2.6);
	float cap=silk(p,t);
	float crest=smoothstep(.12,.81,h+.23*cap);
	float fleck=smoothstep(.45,.77,noise2(p*vec2(.62,1.08)+vec2(t*.075,0.)));
	vec2 moon_dir=normalize(vec2(42.,-91.));
	float angle=max(0.,dot(-sight.xz,moon_dir));
	float moon_path=pow(angle,19.)*grazing;
	ALBEDO=mix(ALBEDO,vec3(.027,.060,.091),grazing*.66);
	EMISSION+=vec3(.009,.031,.055)*grazing+vec3(.19,.29,.39)*moon_path*crest*fleck;
	// The conch rides the same chop as the hull: a lit crest followed by smaller ripples.
	float band=(d-echo_radius);
	float inner_ring=exp(-abs(band+1.2)*2.4)*.43+exp(-abs(band+2.70)*2.1)*.16;
	float surge=(echo+inner_ring*(1.-smoothstep(23.,33.,echo_radius)))*(.66+.34*cap);
	EMISSION+=vec3(.24,.64,.52)*surge;
	if(shore_lights){
		float kiln=broken_light(p,kiln_edge.xy,eye,.78,8.5,t)+broken_light(p,kiln_edge.zw,eye,.73,8.0,t+.8);
		float quay=0.;
		for(int i=0;i<3;i++){
			quay+=quay_wicks[i]*broken_light(p,quay_edge+vec2(float(i)*1.60,0.),eye,.44,6.5,t+float(i)*.38);
		}
		EMISSION+=vec3(.95,.265,.083)*kiln+vec3(1.12,.66,.22)*quay;
	}
	float beacons=pilot_reflection(p,pilot_0,eye,t)+pilot_reflection(p,pilot_1,eye,t)+pilot_reflection(p,pilot_2,eye,t)+pilot_reflection(p,pilot_3,eye,t);
	EMISSION+=vec3(1.0,.51,.17)*beacons*1.9;
	if(mirror_on){
		// The light stops on the near face. Open water outside the crescent stays dark.
		vec2 bearing=normalize(mirror_rock.xy-mirror_source);
		vec2 hit=mirror_rock.xy-bearing*mirror_rock.z;
		vec2 delta=p-mirror_source;
		float span=distance(hit,mirror_source);
		float along=dot(delta,bearing);
		float crosswise=abs(dot(delta,vec2(-bearing.y,bearing.x))+.09*sin(along*5.+t));
		float width=mix(.16,.95,clamp(along/span,0.,1.));
		float shaft=(1.-smoothstep(width*.38,width,crosswise))*smoothstep(.0,.5,along)*(1.-smoothstep(span-.4,span+.4,along));
		vec2 shore=p-mirror_rock.xy;
		float seaward=smoothstep(.12,.8,dot(normalize(shore+vec2(.0001)),-bearing));
		float edge=length(shore)-mirror_rock.z+.11*sin(shore.x*4.);
		float lip=exp(-edge*edge*7.5)*seaward;
		float broken=.18+.82*smoothstep(.08,.62,h+.20*sin(along*7.-t));
		float reach=smoothstep(-.13,.06,mirror_cast-along/span);
		EMISSION+=vec3(1.1,.63,.22)*mirror_cast*(shaft*broken*.87*reach+lip*(.35+.78*broken)*smoothstep(.7,1.,mirror_cast));
	}
	ROUGHNESS=shore_lights?mix(.42,.59,abs(h)):.53;
	SPECULAR=shore_lights?.24:.19;
	METALLIC=shore_lights?.047:0.;
}
