class_name ExitDoor extends Interactable

# Variables
const BUS_STATION_SCENE_PATH := "res://scenes/environments/bus_station.tscn"


func can_leave() -> bool:
	var state_manager := get_tree().get_first_node_in_group("state_manager")
	return state_manager != null and state_manager.can_leave_home()

func leave() -> void:
	var scene_manager := get_tree().get_first_node_in_group("scene_manager")
	if scene_manager == null:
		push_warning("SceneManager group is missing")
		return
	await scene_manager.change_scene(BUS_STATION_SCENE_PATH)
