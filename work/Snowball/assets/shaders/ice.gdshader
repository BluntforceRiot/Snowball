shader_type spatial;
render_mode diffuse_burley;
varying vec3 world;
uniform bool light_traces = false;
uniform sampler2D lake : source_color,filter_linear_mipmap;

float hash21(vec2 p) {
	vec3 q=fract(p.xyx*.1031);
	q+=dot(q,q.yzx+33.33);
	return fract((q.x+q.y)*q.z);
}
float noise(vec2 p) {
	vec2 r=floor(p);
	vec2 f=fract(p);
	f=f*f*(3.-2.*f);
	return mix(mix(hash21(r),hash21(r+vec2(1,0)),f.x),mix(hash21(r+vec2(0,1)),hash21(r+vec2(1,1)),f.x),f.y);
}
void vertex() {
	world = (MODEL_MATRIX * vec4(VERTEX,1.)).xyz;
}
void fragment() {
	vec2 p=world.xz;
	float grind = noise(p*vec2(150.,3.2));
	float white = noise(p*5.)*.12 + noise(p*1.2)*.21+grind*.04;
	float skate = smoothstep(.972,1.,noise(p*vec2(440.,4.1)));
	vec3 base=mix(vec3(.005,.048,.142),vec3(.13,.33,.55),white);
	vec2 ref = vec2(.5 + p.x * .17 + grind * .008, clamp(.43-(p.y+6.)*.026+white*.09,.04,.6));
	vec3 tint = textureLod(lake,ref,3.4).rgb;
	float side = smoothstep(1.58,1.87,abs(p.x));
	vec3 color=mix(base,vec3(.45,.77,.9),side*.5)+vec3(skate*.16);
	float rails = smoothstep(.014,.0,abs(abs(p.x)-1.63)) + .65*smoothstep(.01,0.,abs(abs(p.x)-1.69));
	color = mix(color,vec3(.61,.86,1.),rails);
	float cut=.0;
	for (int i=0; i<4; i++) {
		float n=float(i);
		vec2 q=mat2(vec2(cos(n),sin(n)),vec2(-sin(n),cos(n)))*p;
		float slash=fract(q.x*3.65+q.y*.057+sin(q.y*1.7+n)*.012);
		float scratch=1.-smoothstep(.001,.012,abs(slash-.5));
		cut+=scratch*noise(floor(q*vec2(2.,9.)))*.16;
	}
	float hairline=abs(noise(p*2.69+white*.45)-.53);
	cut+=.067*(1.-smoothstep(.0001,.009,hairline));
	ALBEDO = color+vec3(cut*.57,cut*.88,cut);
	NORMAL=normalize(NORMAL+vec3(.014*(grind-.55),cut*.093,.0));
	EMISSION = tint*.27 + vec3(.007,.021,.044) + vec3(.09,.18,.21)*side;
	// Keep the warm pools of light on the ice when screen-space reflections are off.
	if (light_traces) {
		float band = abs(abs(p.x) - 1.51 + white*.19);
		float glint = .016 / (.011 + 5.*band*band);
		float trail = .28 + .42 * sin(p.y*1.548 - 1.25) + .24 * grind;
		EMISSION += vec3(1.,.62,.23)*glint*max(.0,trail)*.51+tint*.085;
	}
	ROUGHNESS = .168+.11*white;
	METALLIC = .31;
	SPECULAR = .64;
	if(OUTPUT_IS_SRGB){ALBEDO=pow(max(vec3(.0001),ALBEDO),vec3(0.64));}
}
