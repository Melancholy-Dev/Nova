class_name ExitDoor extends Interactable

# Variables
const BUS_STATION_SCENE_PATH := "res://scenes/environments/bus_stop.tscn"


func leave() -> void:
	if not state_manager.can_leave_home():
		return
	GameEvents.open_close_requested.emit(AudioManager.DOOR_OPEN, AudioManager.DOOR_CLOSE)
	GameEvents.scene_requested.emit(BUS_STATION_SCENE_PATH)
