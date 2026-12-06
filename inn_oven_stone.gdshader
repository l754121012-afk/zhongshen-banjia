shader_type spatial;
render_mode cull_disabled;
uniform bool embers=false;
uniform sampler2D grain : repeat_enable, filter_linear_mipmap;
varying vec3 pos;
void vertex(){pos=VERTEX;}
void fragment(){
	if(embers){
		float heat=.73+.12*sin(TIME*2.4+pos.x*62.)+.08*sin(TIME*4.2+pos.x*81.);
		ALBEDO=COLOR.rgb*.32;EMISSION=COLOR.rgb*heat;
	}else{
		vec2 uv=vec2(pos.x+pos.z*.31,pos.y+pos.z*.57)*2.;
		vec3 stone=texture(grain,uv).rgb;
		float soot=exp(-dot(vec2(pos.x-2.06,pos.y-1.20)*vec2(6.,8.),vec2(pos.x-2.06,pos.y-1.20)*vec2(6.,8.)));
		ALBEDO=COLOR.rgb*(.79+.26*stone.r+.09*stone.b)*(1.-.43*soot);
	}
	ROUGHNESS=.94;
}
