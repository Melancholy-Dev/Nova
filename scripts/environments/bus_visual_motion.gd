extends Camera3D

# Variables
var _elapsed := 0.0


func _process(delta: float) -> void:
	_elapsed += delta
	h_offset = sin(_elapsed * TAU * 0.72 + 0.8) * 0.006
	v_offset = sin(_elapsed * TAU * 1.1) * 0.015
