class_name AnimationManager extends Node

# Nodes
@export var animation_player: AnimationPlayer


func _ready() -> void:
	GameEvents.fade_in_requested.connect(_fade_in)
	GameEvents.fade_out_requested.connect(_fade_out)
	animation_player.animation_finished.connect(_on_animation_finished)

func _fade_in() -> void:
	GameEvents.transition_changed.emit(true)
	animation_player.play(&"fade_in")

func _fade_out() -> void:
	GameEvents.transition_changed.emit(true)
	animation_player.play(&"fade_out")
	GameEvents.fade_out_started.emit(animation_player.current_animation_length)

func _on_animation_finished(animation_name: StringName) -> void:
	if animation_name == &"fade_in":
		GameEvents.fade_in_finished.emit()
	elif animation_name == &"fade_out":
		GameEvents.transition_changed.emit(false)
		GameEvents.fade_out_finished.emit()
