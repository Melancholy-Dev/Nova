shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, depth_test_disabled;
stencil_mode read, compare_not_equal, 1;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform float pixel_size : hint_range(1.0, 16.0, 1.0) = 6.0;
uniform float effect_mix : hint_range(0.0, 1.0, 0.01) = 1.0;

void fragment() {
	float scaled_pixel_size = max(1.0, round(pixel_size * VIEWPORT_SIZE.y / 1080.0));
	vec2 pixel_span = vec2(scaled_pixel_size) / VIEWPORT_SIZE;
	vec2 snapped_uv = (floor(SCREEN_UV / pixel_span) + 0.5) * pixel_span;
	vec2 half_pixel = pixel_span * 0.5;
	snapped_uv = clamp(snapped_uv, half_pixel, vec2(1.0) - half_pixel);
	vec3 original = textureLod(screen_texture, SCREEN_UV, 0.0).rgb;
	vec3 pixelated = textureLod(screen_texture, snapped_uv, 0.0).rgb;
	ALBEDO = mix(original, pixelated, effect_mix);
	ALPHA = 1.0;
}
