shader_type spatial;
render_mode cull_disabled;
void vertex(){
	float u=UV.x,v=UV.y;
	float play=sin(3.14159*u)*sin(3.14159*v);
	VERTEX.z+=play*(.17*sin(TIME*1.7-u*4.+v*2.)+.045*sin(TIME*2.6+u*8.));
}
void fragment(){
	float bolt=UV.x*5.3+UV.y*.22;
	float join=abs(fract(bolt)-.5);
	float hem=min(min(UV.x,1.-UV.x),min(UV.y,1.-UV.y));
	float edge=1.-smoothstep(.018,.031+fwidth(hem),hem);
	float stitch=1.-smoothstep(.009,.026+fwidth(bolt),join);
	float patch=step(.53,UV.x)*step(UV.x,.70)*step(.39,UV.y)*step(UV.y,.57);
	float folds=cos(bolt*6.28318)*.026;
	vec3 flax=mix(vec3(.81,.75,.61),vec3(.61,.57,.46),patch*.78);
	flax=mix(flax,vec3(.24,.34,.33),edge*.65);
	flax*=1.-stitch*.20;
	ALBEDO=flax*(.95+folds+.035*sin(UV.x*29.+UV.y*9.));
	BACKLIGHT=flax*.34;ROUGHNESS=.96;SPECULAR=.12;
}
