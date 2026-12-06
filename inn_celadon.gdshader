shader_type spatial;
render_mode cull_disabled;
varying vec3 shape;
varying vec3 facing;
void vertex(){
	shape=VERTEX;
	facing=NORMAL;
	float angle=atan(VERTEX.z,VERTEX.x);
	float upper=smoothstep(.10,.25,VERTEX.y);
	VERTEX.xz*=1.+upper*(.011*sin(3.*angle+.5)+.006*sin(7.*angle-.6));
	VERTEX.y+=upper*(.0035*sin(3.*angle+.6)+.0018*sin(7.*angle));
}
float band(float y,float center,float half_width){
	float aa=max(fwidth(y),.00045);
	return 1.-smoothstep(half_width,half_width+aa,abs(y-center));
}
float segment(vec2 p,vec2 a,vec2 b){
	vec2 v=b-a;
	return length(p-a-clamp(dot(p-a,v)/dot(v,v),0.,1.)*v);
}
void fragment(){
	float a=atan(shape.z,shape.x);
	float y=shape.y;
	float inside=step(dot(facing.xz,shape.xz),0.);
	float clay=1.-smoothstep(.049,.061,y);
	float n=.50+.27*sin(71.*a+2.3*sin(23.*a)+y*13.)+.15*sin(a*127.-y*38.);
	float grain=.5+.5*sin(307.*y+1.3*sin(a*5.));
	vec3 slip=mix(vec3(.57,.393,.207),vec3(.76,.606,.382),.56+.26*n);
	vec3 indigo=mix(vec3(.021,.121,.133),vec3(.066,.26,.27),.31+.34*n+.18*grain);
	float panel=smoothstep(.105,.114,y)*(1.-smoothstep(.186,.193,y));
	slip=mix(slip,indigo,panel*(1.-inside));
	// A continuous stalk of paired laurel leaves is painted under the glaze.
	float u=fract(a*12./6.283185+.17);
	vec2 uv=vec2(u,(y-.109)/.082);
	vec2 leaf_uv=uv-vec2(.50,.43);
	float stem=segment(uv,vec2(-.08,.23),vec2(1.06,.64));
	float aa=max(.008,fwidth(u)*.48);
	float stalk=1.-smoothstep(.014,.022+aa,stem);
	vec2 l=leaf_uv-vec2(-.01,.19);l=vec2(l.x*.67+l.y*.74,-l.x*.74+l.y*.67);
	vec2 r=leaf_uv-vec2(.14,-.075);r=vec2(r.x*.93-r.y*.36,r.x*.36+r.y*.93);
	float blade=min(length(l/vec2(.25,.087)),length(r/vec2(.238,.078)));
	float paint=max(stalk,1.-smoothstep(.89,1.07,blade))*panel*(1.-inside);
	slip=mix(slip,vec3(.65,.59,.388),paint*.96);
	slip=mix(slip,indigo,(band(y,.098,.0032)+band(y,.199,.003)+band(y,.237,.0033))*.95);
	slip=mix(slip,vec3(.305,.105,.042)*(.87+.19*grain),clay);
	slip=mix(slip,vec3(.52,.285,.121),band(y,.052,.0015));
	ALBEDO=slip*(.965+.035*grain);
	ROUGHNESS=mix(.25+.11*n,.89,clay);
	SPECULAR=.48;
}
