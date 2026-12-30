class_name InteractComponent extends Node

# Nodes
@export var interaction_ray: RayCast3D

# Variables
var _transition_active := false
var _diary_open := false
var _conversation_locked := false


func _ready() -> void:
	GameEvents.transition_changed.connect(_on_transition_changed)
	GameEvents.diary_visibility_changed.connect(_on_diary_visibility_changed)
	GameEvents.conversation_staged.connect(_on_conversation_staged)

func _unhandled_input(event: InputEvent) -> void:
	if _transition_active or _diary_open or _conversation_locked:
		return
	if event.is_action_pressed("interact") and not event.is_echo() and interaction_ray.is_colliding():
		GameEvents.interaction_requested.emit(interaction_ray.get_collider() as StaticBody3D)

func _on_transition_changed(active: bool) -> void:
	_transition_active = active

func _on_diary_visibility_changed(open: bool) -> void:
	_diary_open = open

func _on_conversation_staged(_position: Vector3) -> void:
	_conversation_locked = true
