class_name AnimationManager extends Node

# Signals
signal fade_in_finished

# Nodes
@export var animation_player: AnimationPlayer


func _ready() -> void:
	animation_player.animation_finished.connect(_on_animation_finished)

func fade_in_start() -> void:
	animation_player.play(&"fade_in")

func fade_out_start() -> void:
	animation_player.play(&"fade_out")

func _on_animation_finished(animation_name: StringName) -> void:
	if animation_name == &"fade_in":
		fade_in_finished.emit()
