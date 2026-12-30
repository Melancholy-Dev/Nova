class_name Table extends Interactable


func open_diary() -> void:
	if state_manager.can_open_diary():
		GameEvents.diary_requested.emit()
