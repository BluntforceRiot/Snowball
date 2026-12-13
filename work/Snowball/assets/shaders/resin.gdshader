shader_type spatial;
varying vec3 point;
uniform int medal = 0;
uniform sampler2D lake : source_color,filter_linear_mipmap;
float marble(vec3 p){
	return sin(p.x*3.+sin(p.z*2.4)+2.4*sin(p.y*1.97+sin(p.z*2.2+p.x*.46)))+.43*sin(5.6*p.z+2.*cos(p.x*3.3));
}
float frost_seed(vec3 cell) {
	cell=fract(cell*vec3(.1031,.1030,.0973));
	cell+=dot(cell,cell.yzx+33.33);
	return fract((cell.x+cell.y)*cell.z);
}
float flare(vec2 offset,float phase){
	float tick=TIME*2.6+phase;
	vec2 p=offset+vec2(.07*sin(tick*.53),.033*cos(tick*.61));
	vec2 angled=vec2(.966*p.x-.259*p.y,.259*p.x+.966*p.y);
	float core=1.-smoothstep(.004,.048,length(p));
	float rays=exp(-13.*length(p)-95.*min(abs(angled.x),abs(angled.y)));
	return (core+rays)*(.07+.93*pow(max(0.,cos(tick)),4.));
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
	if(medal>0 && medal<4){
		vec3 metal=medal==1 ? vec3(1.,.50,.055) : (medal==2 ? vec3(.72,.82,.95) : vec3(.74,.226,.074));
		vec3 dir=normalize(point);
		// Fine hammered waves, a double inlaid equator and a polar star.
		float lat=abs(dir.y);
		float edge=1.-smoothstep(.007,.019,abs(abs(lat-.64)-.044));
		vec2 q=abs(dir.xy);
		float star=min(min(q.x,q.y),.62*abs(q.x-q.y)+.016);
		float engraving=(1.-smoothstep(.026,.049,star))*(1.-smoothstep(.16,.47,length(q)));
		float etched=max(edge,engraving);
		vec3 alloy=metal*(.89+.11*malachite);
		ALBEDO=mix(alloy,metal*.31,etched);
		float softbox=smoothstep(.08,.99,r.y*.55+.46);
		float ribbon=1.-smoothstep(.015,.13,abs(r.y+.23*r.x-.4));
		vec3 reflection=vec3(.12+.43*softbox+.52*ribbon)+sky*.61;
		EMISSION=metal*reflection*(.96-.67*etched)+vec3(.14,.23,.28)*fresnel;
		METALLIC=.72;
		ROUGHNESS=.17+.13*etched;
	}
	if(medal==4){
		// A cut-crystal shell, internal blue facets and sparse moving starbursts.
		vec3 d=normalize(point);
		vec2 cut=vec2(atan(d.z,d.x)*2.54648,asin(clamp(d.y,-1.,1.))*2.54648);
		cut.x+=.5*mod(floor(cut.y),2.);
		vec2 cell=fract(cut)-.5;
		float triangle=step(0.,cell.y+cell.x);
		float seed=frost_seed(vec3(floor(cut),triangle));
		float gemlight=.52+.48*sin(seed*19.7+TIME*1.45+r.x*2.4);
		float seam=min(.5-max(abs(cell.x),abs(cell.y)),abs(cell.x+cell.y));
		float bevel=1.-smoothstep(0.,.027,seam);
		vec3 ice=mix(vec3(.021,.21,.59),vec3(.34,.96,1.),seed*.36+gemlight*.64);
		ice=mix(ice,vec3(.69,.49,1.),.46*smoothstep(.66,.98,seed));
		vec2 fleck=fract(cut*1.5)-.5;
		float sparkle=frost_seed(vec3(floor(cut*1.5),3.));
		float pulse=pow(max(0.,cos(2.8*TIME+sparkle*52.)),18.);
		float star=exp(-43.*length(fleck))+exp(-8.*length(fleck)-87.*min(abs(fleck.x),abs(fleck.y)));
		float flash=pulse*star*step(.48,sparkle);
		flash+=flare(NORMAL.xy-vec2(-.5,.29),0.)+flare(NORMAL.xy-vec2(.46,.48),2.1)+flare(NORMAL.xy-vec2(.22,-.34),4.2);
		float shine=pow(max(0.,1.-abs(r.y+.3*r.x-.37)),14.);
		ALBEDO=ice*.84;
		EMISSION=ice*(.17+.27*gemlight+.18*vein)+vec3(.32,.78,1.)*(bevel*.32+fresnel*.56)
			+sky*.21+vec3(.54,.83,1.)*shine*.69+vec3(2.1,2.8,3.2)*flash;
		METALLIC=.27;
		ROUGHNESS=.083+.082*seed;
	}
	if(OUTPUT_IS_SRGB){ALBEDO=pow(max(vec3(.0001),ALBEDO),vec3(0.61));}
}
