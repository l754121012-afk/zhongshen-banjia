shader_type spatial;
uniform sampler2D grain:repeat_enable,filter_linear_mipmap_anisotropic;
varying vec3 pane;
varying vec3 room;
void vertex(){
	pane=VERTEX;
	room=MODEL_MATRIX[3].xyz;
}
void fragment(){
	vec2 uv=pane.xy+.5;
	float home=fract(sin(dot(floor(room.xz*.7),vec2(17.3,41.5)))*1457.);
	float upper=smoothstep(.26,.96,uv.y+.23*uv.x);
	float salt=texture(grain,uv*1.16+vec2(home,.2)).r;
	float margin=min(min(uv.x,1.-uv.x),min(uv.y,1.-uv.y));
	float rim=smoothstep(.014,.080,margin);
	float facing=abs(dot(normalize(NORMAL),normalize(VIEW)));
	vec3 quiet=mix(vec3(.030,.052,.049),vec3(.077,.099,.087),home);
	vec3 sky=mix(vec3(.104,.174,.195),vec3(.146,.207,.213),home);
	ALBEDO=mix(quiet,sky,upper*(.24+.36*(1.-facing)))*(.87+.25*salt)*(.66+.34*rim);
	ROUGHNESS=.32+.20*salt;SPECULAR=.37;
}
