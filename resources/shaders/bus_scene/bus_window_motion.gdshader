shader_type spatial;
render_mode unshaded;

uniform vec3 color_a : source_color = vec3(0.25098, 0.08235, 0.16471);
uniform vec3 color_b : source_color = vec3(0.14118, 0.02353, 0.12549);
uniform float repeat_length : hint_range(6.0, 48.0) = 18.0;
uniform float speed : hint_range(0.0, 24.0) = 12.0;
uniform float scroll_direction : hint_range(-1.0, 1.0) = -1.0;

varying vec3 world_position;

void vertex() {
	world_position = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float phase = fract(world_position.x / repeat_length + TIME * speed * scroll_direction / repeat_length);
	// A seamless A -> B -> A ramp, repeated and scrolled along the window.
	float gradient = abs(phase * 2.0 - 1.0);
	ALBEDO = mix(color_b, color_a, gradient);
}
