shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
void fragment() {
	float d=distance(UV,vec2(.5)) * 2.;
	ALBEDO=vec3(.002,.009,.043);
	ALPHA=.62*(1.-smoothstep(.21,.99,d));
}
