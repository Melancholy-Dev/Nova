class_name StateManager extends Node

# Variables
var current_day: int = 1:
	set(value):
		current_day = clampi(value, 1, 7)
var has_eaten := false


func is_player_dressed() -> bool:
	var closet := get_tree().get_first_node_in_group("closet")
	return closet != null and closet.is_player_changed()

func can_leave_home() -> bool:
	return has_eaten and is_player_dressed()

func advance_day() -> void:
	if current_day < 7:
		current_day += 1
	has_eaten = false
