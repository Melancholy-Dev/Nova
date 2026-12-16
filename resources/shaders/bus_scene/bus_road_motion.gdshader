shader_type spatial;
render_mode unshaded;

uniform vec3 asphalt_color : source_color = vec3(0.03529, 0.01569, 0.07451);
uniform vec3 lane_color : source_color = vec3(0.658824, 0.623529, 0.764706);
uniform float lane_offset : hint_range(4.0, 12.0) = 7.0;
uniform float lane_width : hint_range(0.05, 0.5) = 0.18;
uniform float dash_length : hint_range(1.0, 6.0) = 2.8;
uniform float dash_spacing : hint_range(3.0, 12.0) = 6.0;
uniform float speed : hint_range(0.0, 24.0) = 12.0;
uniform float scroll_direction : hint_range(-1.0, 1.0) = -1.0;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Dashed lane lines slide along the road opposite the bus's forward motion.
	float moving_x = world_position.x + TIME * speed * scroll_direction;
	float dash_phase = fract(moving_x / dash_spacing);
	float dash_mask = 1.0 - step(dash_length / dash_spacing, dash_phase);

	float lane_a = 1.0 - step(lane_width * 0.5,
		abs(world_position.z - lane_offset));
	float lane_b = 1.0 - step(lane_width * 0.5,
		abs(world_position.z + lane_offset));
	float lane_mask = max(lane_a, lane_b) * dash_mask;

	ALBEDO = mix(asphalt_color, lane_color, lane_mask);
}
