shader_type canvas_item;
uniform sampler2D lake : source_color, filter_linear_mipmap;
uniform float horizon = 0.36;

void fragment() {
	vec2 p = UV;
	// Crop the lake panorama on narrow displays instead of squeezing it.
	float aspect = SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x;
	float crop = clamp(aspect / 1.77778, 0.23, 1.0);
	p.x = mix(0.36, p.x, crop);
	p.y = 0.548 + (p.y - horizon) * min(1.67,.54/horizon);
	p.y = min(.992,p.y);
	float blend = smoothstep(0.12,0.32,p.y) * (1.0 - smoothstep(0.38,0.55,p.y));
	float arc = sin(p.x * 17.0 + TIME * .26);
	p.y += .013 * blend * arc;
	p.x += .005 * blend * sin(TIME * .19 + p.y * 6.0);
	vec3 sky = texture(lake, p).rgb;
	float shimmer = .95 + .12 * sin(p.x*26.+TIME*.5);
	COLOR = vec4(sky * mix(1.0, shimmer, blend),1.);
}
