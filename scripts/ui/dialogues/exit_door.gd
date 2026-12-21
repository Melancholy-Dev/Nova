class_name ExitDoor extends Interactable

# Variables
const BUS_STATION_SCENE_PATH := "res://scenes/environments/bus_stop.tscn"


func leave() -> void:
	if state_manager == null or not state_manager.can_leave_home():
		return
	var scene_manager := get_tree().get_first_node_in_group("scene_manager")
	if scene_manager == null:
		push_warning("SceneManager group is missing")
		return
	var action := Callable(scene_manager, "change_scene").bind(BUS_STATION_SCENE_PATH)
	var audio_manager := get_tree().get_first_node_in_group("audio_manager")
	if audio_manager != null:
		audio_manager.play_open_close(AudioManager.DOOR_OPEN, AudioManager.DOOR_CLOSE, action)
	else:
		action.call()
