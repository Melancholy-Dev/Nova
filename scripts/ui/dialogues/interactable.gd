class_name Interactable extends StaticBody3D

# Variables
@export var dialogue_resource: DialogueResource
@export var dialogue_cue: String = "start"

func interact() -> void:
	if dialogue_resource == null:
		push_warning("DialogueResource is missing")
		return
	DialogueManager.show_dialogue_balloon(dialogue_resource, dialogue_cue, [self])
