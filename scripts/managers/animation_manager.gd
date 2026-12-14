class_name AnimationManager extends Node

# Signals
signal fade_in_finished
signal fade_out_finished

# Nodes
@export var animation_player: AnimationPlayer

# Variables
const PLAYER_1_TEXTURE := preload("res://assets/characters/player.png")
const PLAYER_2_TEXTURE := preload("res://assets/characters/player_2.png")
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
	var player_sprite := get_tree().get_first_node_in_group("player_sprite")
	if player_sprite == null:
		push_warning("Player sprite group is missing")
		return
	fade_in_start()
	await fade_in_finished
	var current_texture: Texture2D = player_sprite.sprite_frames.get_frame_texture(player_sprite.animation, player_sprite.frame)
	var next_texture := PLAYER_1_TEXTURE if current_texture == PLAYER_2_TEXTURE else PLAYER_2_TEXTURE
	player_sprite.sprite_frames.set_frame(player_sprite.animation, player_sprite.frame, next_texture)
	var sprite_material := player_sprite.material_override as StandardMaterial3D
	if sprite_material != null:
		sprite_material.albedo_texture = next_texture
	fade_out_start()

func _on_animation_finished(animation_name: StringName) -> void:
	if animation_name == &"fade_in":
		fade_in_finished.emit()
	elif animation_name == &"fade_out":
		transition_active = false
		fade_out_finished.emit()
