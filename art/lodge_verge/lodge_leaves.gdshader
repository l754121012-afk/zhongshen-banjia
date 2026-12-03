shader_type spatial;
render_mode world_vertex_coords;

uniform vec4 foliage : source_color = vec4(.40,.51,.35,1.);
instance uniform float plant_height = 3.;
instance uniform float open_crown = 0.;
varying vec3 rest_point;
varying float crown_height;
float noise3(vec3 p){
	vec3 i=floor(p),f=fract(p);
	f=f*f*(3.-2.*f);
	vec3 h=vec3(17.17,31.71,13.37);
	float a=dot(i,h);
	vec4 v=vec4(a,a+h.x,a+h.y,a+h.x+h.y);
	vec4 n=mix(fract(sin(v)*4375.31),fract(sin(v+h.z)*4375.31),f.z);
	return mix(mix(n.x,n.y,f.x),mix(n.z,n.w,f.x),f.y);
}

void vertex(){
	rest_point=VERTEX;
	vec3 root=MODEL_MATRIX[3].xyz;
	float height=clamp((VERTEX.y-root.y)/plant_height,0.,1.);
	crown_height=height;
	float gust=sin(TIME*1.43-root.x*.38-root.z*.22);
	float flutter=sin(TIME*2.62+VERTEX.x*1.8+VERTEX.z*.92);
	float bend=plant_height*height*height*(.013*gust+.004*flutter);
	VERTEX.xz+=vec2(.86,.41)*bend;
}

void fragment(){
	if(open_crown>.5 && noise3(rest_point*1.9)*.54+noise3(rest_point*6.6)*.46<.445){discard;}
	float patches=sin(rest_point.x*3.12+rest_point.y*1.14)*sin(rest_point.z*2.59-rest_point.y*2.03);
	float sun_patch=smoothstep(-.55,.70,patches);
	float canopy=clamp(.68*crown_height+.28*sun_patch+.16*noise3(rest_point*2.13),0.,1.);
	ALBEDO=foliage.rgb*mix(vec3(.68,.88,.91),vec3(1.66,1.34,.85),canopy);
	BACKLIGHT=ALBEDO*.29;
	ROUGHNESS=.91;
}
