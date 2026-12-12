shader_type spatial;
render_mode diffuse_burley;
varying vec3 p;
float hash(vec2 v){
	vec3 h=fract(vec3(v.xyx)*.1031);
	h+=dot(h,h.yzx+33.33);
	return fract((h.x+h.y)*h.z);
}
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
	float grain=hash(floor(p.xz*321.));
	float crust=hash(floor(p.xz*135.));
	float pattern=sin(3.*p.x+sin(3.2*p.z+cos(p.x*1.1)));
	float frost=smoothstep(-.115,.192,p.y+pattern*.039);
	float scatter=smoothstep(.996,1.,crust);
	vec3 sky=mix(vec3(.083,.178,.384),vec3(.303,.506,.856),frost);
	ALBEDO=sky*(.9+.165*grain+.12*crust);
	EMISSION=vec3(.37,.51,.74)*scatter+sky*.07;
	SPECULAR=.48;
	ROUGHNESS=.733-.4*scatter;
	RIM=.27;
	RIM_TINT=.6;
	NORMAL=normalize(NORMAL+vec3(grain-.5,crust-.4,0.)*.149);
	if(OUTPUT_IS_SRGB){ALBEDO=pow(max(vec3(.0001),ALBEDO),vec3(0.58));}
}
