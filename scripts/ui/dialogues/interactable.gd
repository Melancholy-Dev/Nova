class_name Interactable extends StaticBody3D

# Variables
@export var dialogue_resource: DialogueResource
@export var dialogue_cue: String = "start"

func interact() -> void:
	if dialogue_resource == null:
		push_warning("DialogueResource is missing")
		return
	var audio_manager := get_tree().get_first_node_in_group("audio_manager")
	if audio_manager != null:
		audio_manager.play_object_interaction()
	DialogueManager.show_dialogue_balloon(dialogue_resource, dialogue_cue, [self])
