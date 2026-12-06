shader_type spatial;
uniform sampler2D flax:repeat_enable,filter_linear_mipmap_anisotropic;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
	float r=length(pos.xz)/.42;
	vec2 uv=pos.xz*2.85;
	float twill=texture(flax,uv).r;
	float rim=smoothstep(.82,.91,r);
	float crease=(.5+.5*cos(atan(pos.z,pos.x)*17.+sin(r*6.3)))*smoothstep(.50,1.,r);
	vec3 body=mix(vec3(.127,.249,.197),vec3(.24,.36,.245),twill);
	ALBEDO=mix(body,vec3(.075,.14,.11),rim*.69)*(.89+.21*twill-.16*crease);
	ROUGHNESS=.95;SPECULAR=.14;
}
