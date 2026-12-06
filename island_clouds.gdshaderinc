float hash(vec2 p) {
	vec3 k=fract(vec3(p.xyx)*.1031);
	k+=dot(k,k.yzx+33.33);
	return fract((k.x+k.y)*k.z);
}
float noise2(vec2 p) {
	vec2 i=floor(p), f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash(i),hash(i+vec2(1,0)),f.x),mix(hash(i+vec2(0,1)),hash(i+1.),f.x),f.y);
}
float cumulus(vec2 p) {
	return noise2(p)*.55+noise2(p*2.08+11.)*.27+noise2(p*4.23-8.)*.13+noise2(p*8.31)*.05;
}
