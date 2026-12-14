shader_type spatial;
render_mode blend_mix, unshaded;

uniform float scale : hint_range(4.0, 256.0) = 120.0;
uniform float gap : hint_range(1.0, 80.0) = 4.5;
uniform float angle : hint_range(0.0, 360.0) = 45.0;
uniform float pixels_per_unit : hint_range(1.0, 128.0) = 32.0;
uniform float screen_pixel_size : hint_range(1.0, 16.0, 1.0) = 2.0;

uniform vec2 panel_size_m = vec2(6.11865, 3.46421);

uniform vec4 glass_tint : source_color = vec4(0.62, 0.8, 1.0, 0.15);
uniform vec4 stripe_color : source_color = vec4(1.0, 1.0, 1.0, 0.08);
uniform vec4 sun_color : source_color = vec4(1.0, 1.0, 1.0, 0.59);

uniform float dash_cell : hint_range(1.0, 32.0) = 6.0;
uniform float dash_density : hint_range(0.0, 1.0) = 0.75;
uniform float dash_size : hint_range(0.0, 1.0) = 0.2;
uniform bool dashes_enabled = true;

uniform bool border_enabled = true;
uniform float border_size : hint_range(0.01, 20.0) = 1.0;
uniform float border_dash_cell : hint_range(1.0, 32.0) = 15.0;
uniform float border_dash_density : hint_range(0.0, 1.0) = 0.5;
uniform float border_dash_size : hint_range(0.0, 1.0) = 1.0;
uniform bool border_dashes_enabled = true;

varying vec2 world_pos_px;

float hash(float n) {
	return fract(sin(n) * 43758.5453);
}

void vertex() {
	vec3 world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	world_pos_px = world_pos.yz * pixels_per_unit;
}

void fragment() {
	// Quantize this transparent surface to the camera's pixel grid without
	// filtering the player sprite.
	vec2 screen_pixel = SCREEN_UV * VIEWPORT_SIZE;
	vec2 block_center = (floor(screen_pixel / screen_pixel_size) + 0.5) * screen_pixel_size;
	vec2 pixel_offset = block_center - screen_pixel;
	vec2 pixelated_uv = UV + dFdx(UV) * pixel_offset.x + dFdy(UV) * pixel_offset.y;
	vec2 pixelated_world_pos_px = world_pos_px +
		dFdx(world_pos_px) * pixel_offset.x + dFdy(world_pos_px) * pixel_offset.y;
	pixelated_uv = clamp(pixelated_uv, vec2(0.0), vec2(1.0));

	vec2 border_uv = vec2(border_size) / (panel_size_m * pixels_per_unit);
	float is_border = border_enabled
		? float(pixelated_uv.x < border_uv.x || pixelated_uv.x > 1.0 - border_uv.x ||
				pixelated_uv.y < border_uv.y || pixelated_uv.y > 1.0 - border_uv.y)
		: 0.0;

	float rad = angle * PI / 180.0;
	float perp = pixelated_world_pos_px.x * cos(rad) - pixelated_world_pos_px.y * sin(rad);
	float along = pixelated_world_pos_px.x * sin(rad) + pixelated_world_pos_px.y * cos(rad);
	float t = mod(floor(perp), scale);

	float thick = scale * 0.2;
	float thin = scale * 0.07;
	float sub_start = thick + gap;
	float main_line = float(t < thick);
	float sub_line = float(t >= sub_start && t < sub_start + thin);
	float on_stripe = clamp(main_line + sub_line, 0.0, 1.0);

	float main_edge = main_line * float(t < thick * dash_size);
	float sub_local = (t - sub_start) / max(thin, 0.001);
	float sub_edge = sub_line * float(sub_local < dash_size);
	float on_edge = clamp(main_edge + sub_edge, 0.0, 1.0);

	float cell = floor(along / dash_cell);
	float stripe_id = float(sub_line > 0.5);
	float rng = hash(cell * 127.1 + stripe_id * 311.7);
	float sun_mask = dashes_enabled ? on_edge * float(rng > (1.0 - dash_density)) : 0.0;

	vec2 dash_border_uv = vec2(border_size * border_dash_size) /
		(panel_size_m * pixels_per_unit);
	float is_dash_zone = float(pixelated_uv.x < dash_border_uv.x || pixelated_uv.x > 1.0 - dash_border_uv.x ||
		pixelated_uv.y < dash_border_uv.y || pixelated_uv.y > 1.0 - dash_border_uv.y);
	float border_coord = floor(pixelated_world_pos_px.x + pixelated_world_pos_px.y);
	float border_cell = floor(border_coord / border_dash_cell);
	float border_rng = hash(border_cell * 213.7 + 7777.0);
	float border_dash = border_dashes_enabled
		? is_dash_zone * float(border_rng > (1.0 - border_dash_density))
		: 0.0;

	vec3 rgb = glass_tint.rgb;
	rgb = mix(rgb, stripe_color.rgb, on_stripe * (1.0 - is_border) * stripe_color.a);
	rgb = mix(rgb, sun_color.rgb, sun_mask * (1.0 - is_border) * sun_color.a);
	rgb = mix(rgb, stripe_color.rgb, is_border * stripe_color.a);
	rgb = mix(rgb, sun_color.rgb, is_border * border_dash * sun_color.a);

	float alpha = clamp(
		glass_tint.a + on_stripe * (1.0 - is_border) * stripe_color.a +
		is_border * stripe_color.a,
		0.0,
		1.0
	);
	ALBEDO = rgb;
	ALPHA = alpha;
}
