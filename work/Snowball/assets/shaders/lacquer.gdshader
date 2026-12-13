shader_type spatial;
render_mode diffuse_burley;
uniform vec3 low : source_color = vec3(.166,.003,.015);
uniform vec3 high : source_color = vec3(.663,.014,.024);
void fragment() {
	vec3 n = normalize(NORMAL);
	float edge = 1.0 - max(0.,dot(n,VIEW));
	float line = pow(edge,3.);
	vec3 env = reflect(-VIEW,n);
	float sky = smoothstep(-.24,.53,env.y);
	float streak = 1.0 - smoothstep(.04,.14,abs(env.y+env.x*.32-.43));
	float wear = smoothstep(.81,.97,abs(UV.y-.5)*2.);
	ALBEDO = mix(low,high,UV.y*.7+sky*.3);
	EMISSION = vec3(.05,.008,.012)*sky + vec3(.083,.024,.018)*streak
	           + line*mix(vec3(.19,.042,.009),vec3(.14,.225,.35),sky);
	ROUGHNESS = .291+.16*wear;
	METALLIC = .293;
	SPECULAR = .54;
	if(OUTPUT_IS_SRGB){ALBEDO=pow(max(vec3(.0001),ALBEDO),vec3(0.69));}
}
