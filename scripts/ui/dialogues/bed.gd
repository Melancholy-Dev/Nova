class_name Bed extends Interactable


func go_to_sleep() -> void:
	if state_manager == null or not state_manager.can_sleep():
		return
	var scene_manager := get_tree().get_first_node_in_group("scene_manager")
	if scene_manager != null:
		scene_manager.return_to_main_menu()
