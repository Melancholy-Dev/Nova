class_name Bed extends Interactable


func go_to_sleep() -> void:
	if state_manager.can_sleep():
		GameEvents.return_to_menu_requested.emit(true)
