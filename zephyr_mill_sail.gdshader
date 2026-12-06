shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform vec4 canvas : source_color;
uniform vec4 hem : source_color = vec4(.53,.24,.16,1.);
uniform bool livery=false;
uniform sampler2D linen:source_color,repeat_enable,filter_linear_mipmap;
varying vec2 cloth;

void vertex() {
	cloth=UV;
	float belly=max(0.,1.-UV.x-UV.y)*UV.x*UV.y*25.;
	float pressure=smoothstep(.15,.94,length(MODEL_MATRIX[2].xyz));
	VERTEX.x+=belly*pressure*(.074*sin(TIME*3.7+UV.y*8.)+.024*sin(TIME*7.1+UV.x*14.));
}
void fragment(){
	float edge=min(cloth.x,min(cloth.y,1.-cloth.x-cloth.y));
	float width=max(fwidth(edge),.001);
	float red=1.-smoothstep(.010-width,.010+width,edge);
	float broad=fract(cloth.y*3.0);
	float seam=1.-smoothstep(.003,.009+fwidth(broad),min(broad,1.-broad));
	vec2 threads=cloth*vec2(215.,167.);
	vec2 yarn=cos(threads*6.28318)*exp(-3.8*fwidth(threads));
	float bleaching=.035*sin(24.*cloth.x-7.6*cloth.y)+.017*sin(41.*cloth.y);
	float bolt=texture(linen,cloth*vec2(4.,3.)).r;
	vec3 cloth_dye=mix(canvas.rgb,hem.rgb,red*.78);
	if(livery){
		float band=smoothstep(.59,.603,cloth.x)*(1.-smoothstep(.646,.658,cloth.x));
		float threadline=smoothstep(.676,.684,cloth.x)*(1.-smoothstep(.692,.701,cloth.x));
		cloth_dye=mix(cloth_dye,hem.rgb,.64*(band+threadline));
	}
	ALBEDO=cloth_dye*(.94+.14*bolt+bleaching+.033*(yarn.x+yarn.y)-seam*.16);
	BACKLIGHT=canvas.rgb*.53;
	ROUGHNESS=.91;
	SPECULAR=.21;
}