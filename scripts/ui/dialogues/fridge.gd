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
	var action := Callable(self, "_eat_after_open").bind(state_manager, animation_manager)
	var audio_manager := get_tree().get_first_node_in_group("audio_manager")
	if audio_manager != null:
		await audio_manager.play_open_close(AudioManager.FRIDGE_OPEN, AudioManager.FRIDGE_CLOSE, action)
	else:
		await action.call()

func _eat_after_open(state_manager: StateManager, animation_manager: AnimationManager) -> void:
	animation_manager.fade_in_start()
	await animation_manager.fade_in_finished
	state_manager.has_eaten = true
	animation_manager.fade_out_start()
