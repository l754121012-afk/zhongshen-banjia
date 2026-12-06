shader_type spatial;
render_mode diffuse_burley;
uniform vec4 wash : source_color=vec4(.23,.56,.55,1.);
varying vec3 local_point;
void vertex(){ local_point=VERTEX; }
void fragment(){
	vec2 p=UV;
	float side=pow(abs(p.x*2.-1.),3.);
	float back=.62+.30*p.x;
	float lens=.5+.5*sin(p.x*7.0+p.y*.8);
	float rise=fract(p.y*3.-TIME*.47);
	float seed=fract(sin(floor(p.y*3.-TIME*.47)*63.4)*957.2);
	float bead=1.-smoothstep(.024,.052,length(vec2((p.x-.19-.56*seed)*1.5,rise-.5)));
	ALBEDO=wash.rgb*(back+.17*lens)+vec3(.11,.19,.17)*side+vec3(.24,.30,.21)*bead;
	ROUGHNESS=.27+.16*side;
	SPECULAR=.52;
}
