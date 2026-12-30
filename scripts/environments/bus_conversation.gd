class_name BusConversation extends Interactable

# Variables
@export var main_npc: Sprite3D
const HOME_SCENE_PATH := "res://scenes/environments/home.tscn"


func begin_conversation() -> void:
	if not is_instance_valid(main_npc):
		push_warning("The conversation NPC is missing")
		return
	GameEvents.conversation_requested.emit()
	GameEvents.fade_in_requested.emit()
	await GameEvents.fade_in_finished
	await get_tree().create_timer(AudioManager.TRANSITION_SILENCE_SECONDS).timeout
	GameEvents.conversation_staged.emit(main_npc.global_position + Vector3(1.8, 0, 0))
	GameEvents.fade_out_requested.emit()
	await GameEvents.fade_out_finished

func return_home() -> void:
	GameEvents.evening_started.emit()
	GameEvents.scene_requested.emit(HOME_SCENE_PATH)
