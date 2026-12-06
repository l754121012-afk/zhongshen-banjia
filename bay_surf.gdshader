shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void fragment(){
	float d=UV.y;
	float grain=sin(UV.x*.37+sin(UV.x*.082)*3.);
	float swash=sin(d*.94-1.0*TIME+grain+sin(UV.x*.06));
	float breaker=smoothstep(.69,.96,swash)*exp(-d*.31);
	float sand=exp(-d*.17);
	ALBEDO=mix(vec3(.038,.31,.32),vec3(.43,.57,.43),sand);
	ALBEDO=mix(ALBEDO,vec3(.83,.90,.78),breaker);
	ALPHA=(1.-smoothstep(8.,24.,d))*(.33+.44*sand+breaker*.2)*COLOR.a;
}
