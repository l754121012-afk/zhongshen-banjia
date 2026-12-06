shader_type spatial;
render_mode cull_disabled;
uniform sampler2D grit : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D limestone : repeat_enable, filter_linear_mipmap_anisotropic;
uniform float bell_wave = -2.;
varying vec2 position_yard;
float pick(vec2 tile) { return fract(sin(dot(tile,vec2(87.3,251.7)))*43758.54); }
void vertex(){position_yard=VERTEX.xz;}
void fragment(){
	vec2 p=position_yard;
	vec3 grit_sample=texture(grit,p*.39).rgb;
	vec3 lime=texture(limestone,p*.32).rgb;
	// The bell is cast in a circular pit; rectangular firebrick leads back into the kiln.
	vec2 pivot=p-vec2(-3.,-5.);
	float r=length(pivot);
	float theta=atan(pivot.y,pivot.x);
	float ring=floor(r/.435);
	float count=max(6.,floor(6.2831*(ring+.5)*.435/.75+.5));
	float ash=dot(grit_sample,vec3(.25,.56,.19));
	vec2 wheel=vec2((theta/6.2831853+.5)*count+.5*mod(ring,2.),r/.435);
	vec2 course=vec2(p.x/.82,p.y/.425);
	course.x+=.5*mod(floor(course.y),2.);
	bool casting=r<2.61;
	vec2 tile=casting?wheel:course;
	vec2 cell=floor(tile);
	vec2 seam=(.5-abs(fract(tile)-.5))*vec2(.80,.425);
	float joint=min(seam.x,seam.y)+(ash-.5)*.022;
	float facet=smoothstep(.012,.043+fwidth(joint),joint);
	float lip=(1.-smoothstep(.028,.073,joint))*facet;
	vec3 stone=mix(vec3(.274,.218,.163),vec3(.47,.401,.305),pick(cell));
	vec3 fired=mix(vec3(.213,.122,.085),vec3(.42,.251,.160),pick(cell+3.8));
	float fire=1.-smoothstep(1.0,6.3,distance(p,vec2(-5.,-9.8)));
	stone=mix(stone,fired,fire*.93);
	stone*=.80+lime.g*.31+ash*.20;
	float trace=1.-smoothstep(.012,.036+fwidth(r),min(abs(r-2.607),min(abs(r-1.737),abs(r-.867))));
	stone=mix(stone,vec3(.252,.219,.125)*(.7+.68*ash),trace*.83);
	vec3 surface=mix(vec3(.212,.174,.130)*(.87+.31*ash),stone*(.98+.17*lip),facet);
	float cinder=1.-smoothstep(.50,2.7,distance(p,vec2(-5.,-9.15))+lime.b*.6);
	float dust=smoothstep(-4.7,-1.2,p.y+.86*(lime.g-.5))*(.26+.52*smoothstep(.27,.62,ash+.17*lime.r));
	dust=max(dust,.45*smoothstep(-11.6,-13.1,p.x+.48*ash));
	vec3 limestone_dust=mix(vec3(.269,.199,.13),vec3(.358,.288,.185),ash);
	surface=mix(surface,limestone_dust,dust);
	float echo=1.-smoothstep(.0,.48,abs(r-bell_wave));
	EMISSION=vec3(.90,.36,.075)*trace*echo*(1.-dust);
	ALBEDO=surface*mix(vec3(1.),vec3(.47,.46,.47),cinder*.84);
	float relief=((facet*.010+lime.r*.013+ash*.006)*(1.-dust*.76));
	vec3 direction_x=dFdx(VERTEX), direction_y=dFdy(VERTEX);
	vec3 slope_x=cross(direction_y,NORMAL), slope_y=cross(NORMAL,direction_x);
	float area=dot(direction_x,slope_x);
	NORMAL=normalize(NORMAL-sign(area)*(slope_x*dFdx(relief)+slope_y*dFdy(relief))/max(.00001,abs(area)));
	ROUGHNESS=mix(.97,.76,facet*.71);SPECULAR=.19;
}
