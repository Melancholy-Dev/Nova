class_name Fridge extends Interactable


func has_eaten() -> bool:
	var state_manager := get_tree().get_first_node_in_group("state_manager")
	return state_manager != null and state_manager.has_eaten

func eat() -> void:
	var state_manager := get_tree().get_first_node_in_group("state_manager")
	var animation_manager := get_tree().get_first_node_in_group("animation_manager")
	if state_manager == null or animation_manager == null:
		push_warning("StateManager or AnimationManager group is missing")
		return
	animation_manager.fade_in_start()
	await animation_manager.fade_in_finished
	state_manager.has_eaten = true
	animation_manager.fade_out_start()
