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
	var action := Callable(scene_manager, "change_scene").bind(BUS_STATION_SCENE_PATH)
	var audio_manager := get_tree().get_first_node_in_group("audio_manager")
	if audio_manager != null:
		await audio_manager.play_open_close(AudioManager.DOOR_OPEN, AudioManager.DOOR_CLOSE, action)
	else:
		await action.call()
