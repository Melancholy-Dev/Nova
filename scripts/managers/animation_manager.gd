class_name AnimationManager extends Node

# Signals
signal fade_in_finished
signal fade_out_finished

# Nodes
@export var animation_player: AnimationPlayer

# Variables
const PLAYER_1_TEXTURE: Texture2D = preload("res://assets/characters/player/player.png")
const PLAYER_1_BACK_TEXTURE: Texture2D = preload("res://assets/characters/player/player_back.png")
const PLAYER_2_TEXTURE: Texture2D = preload("res://assets/characters/player/player_2.png")
const PLAYER_2_BACK_TEXTURE: Texture2D = preload("res://assets/characters/player/player_2_back.png")
var transition_active := false


func _ready() -> void:
	animation_player.animation_finished.connect(_on_animation_finished)

func fade_in_start() -> void:
	transition_active = true
	animation_player.play(&"fade_in")

func fade_out_start() -> void:
	transition_active = true
	animation_player.play(&"fade_out")

func change_player_sprite() -> void:
	var player_sprite := get_tree().get_first_node_in_group("player_sprite") as AnimatedSprite3D
	if player_sprite == null:
		push_warning("Player sprite group is missing")
		return
	var player := player_sprite.get_parent() as Player
	if player == null:
		push_warning("Player sprite has no Player parent")
		return
	fade_in_start()
	await fade_in_finished
	player.set_outfit_2(not player.is_outfit_2())
	fade_out_start()

func _on_animation_finished(animation_name: StringName) -> void:
	if animation_name == &"fade_in":
		fade_in_finished.emit()
	elif animation_name == &"fade_out":
		transition_active = false
		fade_out_finished.emit()
