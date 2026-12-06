// One plan drives the planted plots and the earth below them. R and G are
// the curved field edge and depth in metres; B selects the age of the crop.
uniform sampler2D field_plan : repeat_disable, filter_linear, hint_default_black;
vec3 bell_field_cover(vec3 base, vec2 world_pos, vec2 roads, RoadSoil local_soil, float variation) {
	bool left=roads.x<0.;
	float distance=left ? -roads.x : roads.y;
	if(distance<4.75 || distance>60.) return base;
	float longitude=(world_pos.x+.5)/1601.;
	float shore=left ? .125 : .375;
	vec4 rock=texture(field_plan,vec2(longitude,shore+.50));
	float rise=rock.g;
	float apron=distance-rock.r*64.+(variation-.5)*1.65;
	float foot=smoothstep(-3.0-rise*3.6,-1.45,apron)*(1.-smoothstep(.55,4.4,apron))*rock.a;
	vec3 chips=mix(vec3(.226,.223,.177),vec3(.39,.351,.262),local_soil.fine_height);
	chips*=.80+.24*local_soil.seedbed+.085*variation;
	base=mix(base,chips,foot*(.62+.26*local_soil.seedbed)*smoothstep(4.75,6.55,distance));
	vec4 plan=texture(field_plan,vec2(longitude,shore));
	float width=plan.g*64.;
	float across=distance-plan.r*64.;
	float edge=min(across,width-across)+(local_soil.seedbed-.5)*1.50;
	float cover=smoothstep(-.83,.94,edge)*smoothstep(0.,.46,plan.a);
	if(cover<=.001) return base;
	float fraction=across/max(1.,width);
	float row_count=plan.b>.5 ? 3. : 2.;
	float maturity=clamp((fract(plan.b*2.)-.06)/.87,0.,1.);
	float canopy_lane=(fraction*row_count-.43)+.065*sin(world_pos.x*.15)+.048*(variation-.5);
	float drip=1.-smoothstep(.06,.37,abs(fract(canopy_lane+.5)-.5));
	float blade=across*(.46+.11*maturity)+world_pos.x*.029+.16*variation;
	float furrow=abs(fract(blade)-.5);
	float shoulder=1.-smoothstep(.04,.19+min(.12,fwidth(blade)),furrow);
	float young=smoothstep(.24,.75,maturity);
	vec3 tilled=mix(vec3(.242,.145,.077),vec3(.296,.229,.115),young);
	tilled=mix(tilled,local_soil.dust,.18+.20*local_soil.fine_height);
	vec3 herbage=mix(vec3(.095,.132,.053),vec3(.224,.235,.089),young);
	float weeds=smoothstep(.31,.72,.66*variation+.34*local_soil.seedbed);
	vec3 field=mix(tilled,herbage,.17+drip*(.45+.32*weeds));
	field*=.91+.12*variation+.10*local_soil.fine_height-.082*shoulder*(1.-drip*.75);
	// The track at the ends of each plot is bleached by turns of the cart.
	field=mix(local_soil.dust,field,smoothstep(.08,1.5,edge)*.90+.10);
	float entrance=(1.-smoothstep(.47,.90,plan.a))*(1.-smoothstep(2.0,8.8,across));
	field=mix(field,local_soil.dust*(.92+.07*variation),entrance*.87);
	return mix(base,field,cover*.89);
}
