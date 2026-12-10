class_name Interactable extends StaticBody3D

# Nodes
@onready var state_manager := get_tree().get_first_node_in_group("state_manager")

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

func get_current_day() -> int:
	return state_manager.current_day
