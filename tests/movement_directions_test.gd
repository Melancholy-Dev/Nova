extends SceneTree

func _initialize() -> void:
	call_deferred("_check_directions")

func _check_directions() -> void:
	var player_script: GDScript = load("res://scripts/player/player.gd")
	assert(player_script._snap_direction(Vector2.ZERO) == Vector2.ZERO)
	for i in range(8):
		var expected := Vector2.RIGHT.rotated(i * TAU / 8.0)
		assert(player_script._snap_direction(expected.rotated(0.2)).is_equal_approx(expected))
		assert(player_script._snap_direction(expected.rotated(-0.2)).is_equal_approx(expected))
	print("Eight-direction movement checks passed")
	quit()
