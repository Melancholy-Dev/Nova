class_name Fridge extends Interactable


func eat() -> void:
	if state_manager.is_final_day() and not state_manager.is_evening:
		return
	GameEvents.open_close_requested.emit(AudioManager.FRIDGE_OPEN, AudioManager.FRIDGE_CLOSE)
	GameEvents.fade_in_requested.emit()
	await GameEvents.fade_in_finished
	GameEvents.meal_consumed.emit()
	GameEvents.fade_out_requested.emit()
