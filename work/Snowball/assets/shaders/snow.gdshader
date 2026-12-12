shader_type spatial;
render_mode diffuse_burley;
varying vec3 local_vertex;
float hash31(vec3 p) {
	p=fract(p*.1031);
	p+=dot(p,p.yzx+33.33);
	return fract((p.x+p.y)*p.z);
}
void vertex() {
	local_vertex=VERTEX;
	VERTEX+=NORMAL*.0033*(hash31(floor(VERTEX*134.))-.5);
}
void fragment() {
	vec3 p=local_vertex*118.;
	float grain=hash31(floor(p*2.61));
	float pore=hash31(floor(p*.89));
	float shade=clamp(.64+NORMAL.y*.37,.12,1.);
	vec3 powder=mix(vec3(.48,.64,.88),vec3(.99,.986,.91),shade);
	ALBEDO=powder*(.85+.125*grain+.096*pore);
	ROUGHNESS=.76-.46*step(.979,grain);
	RIM=.28;
	RIM_TINT=.45;
	SPECULAR=.46;
	NORMAL=normalize(NORMAL+vec3(grain-.5,pore-.5,0.)*.156);
	if(OUTPUT_IS_SRGB){ALBEDO=pow(max(vec3(.0001),ALBEDO),vec3(0.92));}
}
