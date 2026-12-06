shader_type spatial;
render_mode cull_disabled;
uniform sampler2D aggregate : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D cliff_scan : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D limestone_beds : repeat_enable, filter_linear_mipmap_anisotropic;
uniform bool night=false;
varying vec3 world;
varying vec3 axis;
varying vec3 survey;
void vertex(){
	world=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
	axis=normalize(MODEL_NORMAL_MATRIX*NORMAL);
	survey=COLOR.rgb;
}
void fragment(){
	vec3 n=normalize(axis);
	vec2 uv=abs(n.x)>abs(n.z)?world.zy:world.xy;
	float wide=texture(aggregate,world.xz*.0103+vec2(.44,.27)).g;
	float rock=texture(aggregate,uv*.083+vec2(.15,.42)).r;
	float course=world.y*.087+world.x*.027-world.z*.058+wide*.55+1.3*sin(world.x*.029+world.z*.016);
	float bedding=1.-smoothstep(.04,.14+min(.23,fwidth(course)),abs(fract(course)-.48));
	float lamina=sin(course*.83+sin(world.x*.031))*0.5+0.5;
	vec3 limestone=mix(vec3(.33,.325,.305),vec3(.76,.70,.54),.28+.39*rock+.27*lamina);
	limestone*=1.-bedding*(.12+.17*wide)*smoothstep(.10,.70,rock);
	float cover=smoothstep(.55,.84,n.y+(wide-.44)*.24)*smoothstep(.03,.19,survey.b)*(1.-smoothstep(.55,.86,survey.b));
	vec3 pasture=mix(vec3(.171,.232,.135),vec3(.388,.432,.232),wide);
	float crag=texture(aggregate,world.xz*.014+world.y*vec2(.002,-.004)).r;
	float drainage=smoothstep(.22,.55,crag+n.x*.19-n.z*.12);
	vec2 strike=vec2(uv.x*.047,uv.y*.047)+vec2(.071,-.109)*wide;
	vec3 scan=texture(cliff_scan,strike).rgb;
	vec3 drift=texture(cliff_scan,vec2(-uv.y,uv.x)*.021+vec2(.76,.28)).rgb;
	scan=mix(scan,drift,.31*wide);
	limestone*=.53+.29*scan.r+.28*scan.g+.24*scan.b;
	float woods=smoothstep(.28,.61,crag)*smoothstep(.30,.72,wide);
	pasture=mix(pasture,vec3(.073,.126,.065),woods*.90);
	vec3 rock_shadow=limestone*vec3(.56,.61,.63);
	limestone=mix(rock_shadow,limestone,drainage);
	// The iron-stained slip face is warmer below the pale cap. Runnels
	// remain cool and the exposed ledge catches the low sun above them.
	float scarp=1.-smoothstep(.38,.78,n.y);
	float bed_height=world.y*.13-world.x*.029+world.z*.048+drift.g*.24;
	float undercut=(1.-smoothstep(.06,.28,abs(fract(bed_height)-.48)))*scarp;
	vec3 beds=texture(limestone_beds,uv*.025+vec2(wide*.036,drift.g*.021)).rgb;
	float cap=smoothstep(.14,.64,scan.g)*scarp;
	limestone*=mix(.72,1.21,smoothstep(.13,.79,beds.g))*(.91+.15*beds.b);
	pasture=mix(pasture,pasture*vec3(.65,.77,.61),beds.r*.41);
	limestone=mix(limestone*vec3(.88,.77,.70),limestone*vec3(1.20,1.12,1.03),cap);
	limestone*=1.-.24*undercut;
	pasture=mix(pasture,pasture*vec3(.68,.83,.72),woods*.60);
	vec3 pigment=mix(limestone,pasture,cover)*(.56+.60*survey.r);
	if(night)pigment*=vec3(.56,.65,.74);
	ALBEDO=pigment;
	EMISSION=pigment*.14*(1.-max(0.,n.y))*vec3(.80,.89,1.);
	ROUGHNESS=.96;
}