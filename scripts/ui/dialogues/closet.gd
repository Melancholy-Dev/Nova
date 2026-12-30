class_name Closet extends Interactable


func change_clothes() -> void:
	if state_manager.is_final_day() and not state_manager.is_evening:
		return
	GameEvents.open_close_requested.emit(AudioManager.DOOR_OPEN, AudioManager.DOOR_CLOSE)
	GameEvents.fade_in_requested.emit()
	await GameEvents.fade_in_finished
	GameEvents.clothes_change_applied.emit()
	GameEvents.fade_out_requested.emit()
	await GameEvents.fade_out_finished


func is_player_changed() -> bool:
	return state_manager.has_changed_clothes
