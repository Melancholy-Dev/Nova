class_name Interactable extends StaticBody3D

# Nodes
@onready var state_manager := get_tree().get_first_node_in_group("state_manager")

# Variables
@export var dialogue_resource: DialogueResource
@export var dialogue_cue: String = "start"


func _ready() -> void:
	if dialogue_resource != null and can_process():
		GameEvents.interaction_requested.connect(_on_interaction_requested)

func _on_interaction_requested(target: StaticBody3D) -> void:
	if target != self:
		return
	GameEvents.object_interacted.emit()
	DialogueManager.show_dialogue_balloon(dialogue_resource, dialogue_cue, [self])

func get_current_day() -> int:
	return state_manager.current_day
