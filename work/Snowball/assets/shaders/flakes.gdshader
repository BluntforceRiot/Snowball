shader_type spatial;
render_mode unshaded, shadows_disabled;
uniform float seconds;

void vertex() {
	float id = float(INSTANCE_ID);
	VERTEX.x += INSTANCE_CUSTOM.w * .45 * sin(id + seconds * .653);
	float y = INSTANCE_CUSTOM.x;
	VERTEX.y += INSTANCE_CUSTOM.w * (mod(y - seconds * (.48 + .048*mod(id,8.)),6.5) - .1);
}
void fragment() {
	ALBEDO = vec3(.86,1.05,1.46);
}
