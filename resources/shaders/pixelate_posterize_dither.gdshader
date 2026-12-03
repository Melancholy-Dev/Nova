// Pixelate + Posterize (screen or sprite) — Godot 4 canvas_item
// MIT License. AI-assisted (code + text).
shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;
// true = pixelate everything behind this node (ColorRect over the screen)
// false = pixelate this sprite's own texture
uniform bool use_screen = true;
uniform float pixel_size : hint_range(1.0, 64.0, 1.0) = 6.0;
uniform float color_steps : hint_range(0.0, 32.0, 1.0) = 6.0; // 0 = no posterize
uniform float dither_amount : hint_range(0.0, 1.0) = 0.35;
uniform float saturation : hint_range(0.0, 2.0) = 1.1;
uniform vec4 tint : source_color = vec4(1.0);
uniform float effect_mix : hint_range(0.0, 1.0) = 1.0;

float bayer4(vec2 p) {
	ivec2 i = ivec2(mod(p, 4.0));
	int idx = i.x + i.y * 4;
	const float m[16] = float[16](0.0, 8.0, 2.0, 10.0, 12.0, 4.0, 14.0, 6.0,
		3.0, 11.0, 1.0, 9.0, 15.0, 7.0, 13.0, 5.0);
	return m[idx] / 16.0 - 0.5;
}

void fragment() {
	vec2 px_size = use_screen ? SCREEN_PIXEL_SIZE : TEXTURE_PIXEL_SIZE;
	vec2 uv = use_screen ? SCREEN_UV : UV;
	vec2 cell = floor(uv / (px_size * pixel_size));
	vec2 snapped_uv = (cell + 0.5) * px_size * pixel_size;
	vec4 src = use_screen ? texture(screen_tex, uv) : texture(TEXTURE, uv);
	vec4 col = use_screen ? texture(screen_tex, snapped_uv) : texture(TEXTURE, snapped_uv);
	if (!use_screen) { col *= COLOR; src *= COLOR; }

	float grey = dot(col.rgb, vec3(0.299, 0.587, 0.114));
	col.rgb = mix(vec3(grey), col.rgb, saturation);
	if (color_steps > 0.0) {
		float d = bayer4(cell) * dither_amount / color_steps;
		col.rgb = floor((col.rgb + d) * color_steps + 0.5) / color_steps;
	}
	col.rgb = clamp(col.rgb * tint.rgb, 0.0, 1.0);
	if (!use_screen) { col.a = step(0.5, col.a); }
	COLOR = mix(src, col, effect_mix);
}
