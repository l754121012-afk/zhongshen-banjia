shader_type spatial;
uniform vec4 brine : source_color;
uniform sampler2D grit : repeat_enable,filter_linear_mipmap;
varying vec2 ground;
void vertex(){ground=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;}
void fragment(){
	float fleck=texture(grit,ground*.28).g;
	float shore=min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y));
	float crust=1.-smoothstep(.018,.13,shore+.045*(fleck-.5));
	float ripple=sin(ground.y*4.6+ground.x*.5+TIME*1.5+2.*fleck);
	float reflection=pow(1.-abs(dot(normalize(VIEW),NORMAL)),2.);
	vec3 water=mix(brine.rgb,vec3(.41,.57,.57),.42*reflection+.05*ripple+.06);
	ALBEDO=mix(water,vec3(.75,.73,.60)*(.72+.43*fleck),crust);
	ROUGHNESS=mix(.20,.82,crust);SPECULAR=.44;
}
