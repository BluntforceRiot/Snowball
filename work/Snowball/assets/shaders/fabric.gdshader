shader_type spatial;
render_mode diffuse_burley;
uniform vec3 dye: source_color=vec3(.8,.08,.12);
uniform vec3 trim: source_color=vec3(1.,.76,.31);
uniform float pile=0.;
uniform float stripe=0.;
uniform float repeat=12.;
uniform float weave=92.;
uniform float sheen=.72;
uniform sampler2D atlas : source_color, filter_linear_mipmap;
uniform int swatch;
uniform int pattern = 0;

float hash21(vec2 p) {
	vec3 h=fract(vec3(p.xyx)*.1031);
	h+=dot(h,h.yzx+33.33);
	return fract((h.x+h.y)*h.z);
}
void vertex() {
	VERTEX+=NORMAL*pile*(hash21(UV*vec2(376.,233.))-.38);
}
void fragment() {
	vec2 tex=UV*vec2(weave,weave*.337);
	float thread=sin((tex.x+.75*abs(fract(tex.y)-.5))*6.28318);
	float grain=hash21(floor(tex*vec2(8.,7.)));
	float tone=1.-.155*smoothstep(.05,.50,abs(UV.y-.5));
	tone*=.88+.19*grain+.10*thread;
	float embroidery=0.;
	if (stripe>.0){
		vec2 unit=abs(fract(UV*vec2(repeat,1.))-.5);
		float diamond=unit.x+1.52*unit.y;
		embroidery=max(1.-smoothstep(.036,.048,abs(diamond-.279)),1.-smoothstep(.015,.028,abs(unit.y-.274)));
		embroidery=max(embroidery,1.-smoothstep(.074,.09,diamond));
		if(pattern>0){
			// Embroidered snow crystals, firs, aurora waves, and gold stars.
			float crossbar=min(unit.x,abs(unit.x*.5-unit.y*.866));
			if(pattern==1){embroidery=max(embroidery*.52,1.-smoothstep(.02,.047,crossbar));}
			if(pattern==2){
				float tree=.13+.1*floor(UV.y*3.)-fract(UV.y*3.)*.12;
				embroidery=1.-smoothstep(tree-.02,tree+.02,unit.x);
			}
			if(pattern==3){embroidery=1.-smoothstep(.038,.072,abs(unit.y-.11-.19*unit.x*2.));}
			if(pattern>=4){embroidery=max(embroidery,1.-smoothstep(.014,.028,unit.x*unit.y));}
		}
	}
	vec2 offset=vec2(float(swatch % 2),float(swatch/2))*.5;
	vec2 size=swatch==1?vec2(4.,.7):vec2(2.,.86);
	if (swatch==0) {size=vec2(2.,1.);}
	if (swatch==3) {size=vec2(3.,.62);}
	vec2 cloth=abs(fract(UV*size*.5)*2.-1.);
	vec3 fiber=texture(atlas,offset+.008+cloth*.484).rgb;
	if(OUTPUT_IS_SRGB){fiber=pow(fiber,vec3(2.2));}
	float weight=fiber.r*.8+fiber.g*.2;
	float relief=clamp((weight-.29)*1.26+.84,.28,1.29);
	vec3 finish=dye*relief;
	if(swatch==0){finish=dye*(.44+weight*2.37);}
	if(swatch==1){finish=dye*(.26+weight*.79);}
	if(swatch==2){finish=dye*(.77+weight*4.6);}
	ALBEDO=mix(finish,trim*(.7+relief*.26),embroidery*stripe)*tone;
	AO=clamp(.52+relief*.52,.0,1.);
	ROUGHNESS=sheen;
	RIM=.34;
	RIM_TINT=.8;
	SPECULAR=.27;
	NORMAL=normalize(NORMAL+vec3(thread,grain-.5,sin(tex.y*6.28))*(.021+.13*min(pile*80.,1.)));
}
