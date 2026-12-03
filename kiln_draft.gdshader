shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled;
instance uniform float offset=0.;
void vertex(){
	MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]);
}
float hash(vec2 p){return fract(sin(dot(p,vec2(43.71,17.23)))*43758.5);}
float smoke(vec2 p){
	vec2 f=fract(p);f=f*f*(3.-2.*f);vec2 i=floor(p);
	return mix(mix(hash(i),hash(i+vec2(1.,0.)),f.x),mix(hash(i+vec2(0.,1.)),hash(i+1.),f.x),f.y);
}
void fragment(){
	float h=1.-UV.y;
	vec2 flow=vec2(UV.x*4.+offset,h*4.-TIME*.42);
	float noise=smoke(flow)*.66+smoke(flow*2.1)*.34;
	float middle=.32+h*.31+.075*sin(h*5.7-TIME*.55+offset);
	float width=.10+.24*h;
	float shape=1.-smoothstep(width*.3,width,abs(UV.x-middle+(noise-.5)*.16));
	ALBEDO=mix(vec3(.50,.18,.071),vec3(.27,.34,.38),smoothstep(0.,.39,h));
	ALPHA=shape*(.18+.48*noise)*smoothstep(0.,.1,h)*(1.-smoothstep(.53,1.,h));
}
