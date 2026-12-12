shader_type spatial;
varying vec3 point;
uniform sampler2D lake : source_color,filter_linear_mipmap;
float marble(vec3 p){
	return sin(p.x*3.+sin(p.z*2.4)+2.4*sin(p.y*1.97+sin(p.z*2.2+p.x*.46)))+.43*sin(5.6*p.z+2.*cos(p.x*3.3));
}
void vertex(){point=VERTEX;}
void fragment() {
	vec3 p=point*1.64;
	float v=marble(p);
	p+=v*.46;
	float swirls=marble(p+v*.27)+.27*marble(p*3.)+.14*marble(p*5.1);
	float malachite=smoothstep(-1.35,.87,swirls);
	float vein=1.-smoothstep(.026,.17,abs(swirls-.633));
	vec3 a=mix(vec3(.002,.025,.032),vec3(.006,.211,.118),malachite);
	ALBEDO=a+vein*vec3(.039,.216,.126);
	vec3 r=reflect(-VIEW,NORMAL);
	vec2 uv=vec2(.5+.4*r.x,.51-.5*r.y);
	vec3 sky=textureLod(lake,uv,1.26).rgb;
	float fresnel=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),2.);
	EMISSION=sky*(.07+.51*fresnel)+vec3(.002,.014,.018)+vec3(.12,.34,.31)*fresnel;
	METALLIC=.23;
	ROUGHNESS=.106+.045*vein;
	SPECULAR=.84;
	CLEARCOAT=.47;
	CLEARCOAT_ROUGHNESS=.13;
	if(OUTPUT_IS_SRGB){ALBEDO=pow(max(vec3(.0001),ALBEDO),vec3(0.61));}
}
