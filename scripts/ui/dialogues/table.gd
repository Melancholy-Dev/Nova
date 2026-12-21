class_name Table extends Interactable


func open_diary() -> void:
	if not state_manager.can_open_diary():
		return
	var diary := get_tree().get_first_node_in_group("diary_panel")
	if diary != null:
		diary.open_diary()
