shader_type spatial;
render_mode cull_disabled;
varying vec3 shape;
void vertex(){shape=VERTEX;}
void fragment(){
	float a=atan(shape.z,shape.x);
	float y=shape.y+.0023*sin(a*3.+.6)+.0015*sin(a*8.);
	float clay=1.-smoothstep(.036,.049,y);
	float ring=min(abs(y-.108),abs(y-.184));
	float stroke=(1.-smoothstep(.0025,.0048,ring));
	float arc=abs(y-.143-.020*cos(a*13.));
	float painted=1.-smoothstep(.0032,.0066,arc);
	float blue=smoothstep(.097,.118,y)*(1.-smoothstep(.176,.197,y));
	vec3 slip=mix(vec3(.53,.396,.233),vec3(.128,.337,.32),blue);
	slip=mix(slip,vec3(.067,.185,.193),stroke);
	slip=mix(slip,vec3(.54,.57,.388),painted*blue*.84);
	slip=mix(slip,vec3(.49,.204,.096),clay);
	float toe=1.-smoothstep(.004,.011,abs(y-.230));
	slip=mix(slip,vec3(.39,.237,.107),toe*.79);
	ALBEDO=slip*(.95+.04*cos(193.*y));
	ROUGHNESS=mix(.37,.85,clay);
	SPECULAR=.35;
}
