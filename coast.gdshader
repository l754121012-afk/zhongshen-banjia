shader_type spatial;
render_mode diffuse_burley;
varying vec3 world_point;
uniform vec4 shade : source_color=vec4(0.18,0.51,0.54,1);
uniform vec4 light_water : source_color=vec4(0.48,0.73,0.72,1);
uniform bool west_bay=false;
void vertex(){world_point=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	vec2 q=world_point.xz;
	float ripple=sin(q.x*1.35+sin(q.y*2.8+TIME*0.6)+TIME*0.65);
	float patch=sin(q.y*3.0-q.x*0.22+TIME*0.39);
	float gleam=smoothstep(0.90,0.985,ripple)*smoothstep(0.54,0.92,patch);
	ALBEDO=mix(shade.rgb,light_water.rgb,0.19+0.12*sin(q.y*0.35)+gleam*0.58);
	ROUGHNESS=.50;
	SPECULAR=.24;
	if (west_bay) {
		float region=1.;
		float cove=19.+27.*smoothstep(43.,66.,q.x)*(1.-smoothstep(108.,137.,q.x));
		float offshore=max(max(max(-16.-q.x,q.x-204.),max(-q.y-19.,q.y-cove)),0.);
		float shallow=1.-smoothstep(.35,12.,offshore);
		float phase1=dot(q,vec2(.45,.73))+TIME*.64;
		float phase2=dot(q,vec2(-.96,1.60))-TIME*.88+.66*sin(phase1*.53);
		float crosswind=sin(q.x*.16-q.y*.09+TIME*.13);
		float phase3=dot(q,vec2(1.12,2.73))+1.85*crosswind+.92*sin(q.x*.61+q.y*.44)+TIME*1.12;
		float detail=1.-smoothstep(.16,.87,fwidth(phase3));
		vec2 slope=.042*cos(phase1)*vec2(.48,.81)+.033*cos(phase2)*vec2(-.51,.86)
			+.024*cos(phase3)*vec2(.14,.99)*detail;
		vec3 normal_in_view=normalize(mat3(VIEW_MATRIX)*vec3(-slope.x,1.,-slope.y));
		float fresnel=pow(1.-clamp(dot(normal_in_view,normalize(VIEW)),0.,1.),3.4);
		float crossing=.5+.5*sin(q.x*.09+q.y*.16+.91*crosswind);
		vec3 deep=mix(vec3(.010,.087,.132),vec3(.022,.173,.213),.26+.47*crossing);
		vec3 sea=mix(deep,vec3(.074,.344,.304),shallow*(.71+.21*crossing));
		sea=mix(sea,vec3(.12,.266,.34),fresnel*.77);
		// Broken, wind-aligned catspaws are visible only across exposed stretches.
		float gust=smoothstep(.42,.83,crossing*.63+.37*(.5+.5*crosswind));
		float cap=smoothstep(.83,.98,sin(phase3))*smoothstep(.13,.79,sin(phase2))*gust*detail;
		sea+=vec3(.053,.079,.082)*cap;
		float advancing=offshore-.90-.40*sin(.7*TIME+.28*q.x)-.29*crosswind;
		float foam=(1.-smoothstep(.08,.39,abs(advancing)))*shallow*smoothstep(-.62,.56,sin(phase1)+.41*sin(phase2));
		sea=mix(sea,vec3(.42,.54,.49),foam*.62);
		ALBEDO=mix(ALBEDO,sea,region);
		NORMAL=normalize(mix(NORMAL,normal_in_view,region*.68));
		ROUGHNESS=mix(.50,.46+.095*crossing,region);
		SPECULAR=mix(.24,.15,region);
	}
}
