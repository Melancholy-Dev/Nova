class_name Player extends CharacterBody3D

# Nodes
@export var mc: MovementComponent
@onready var player_sprite := get_node("AnimatedSprite3D") as AnimatedSprite3D

# Variables
var _is_outfit_2 := false
var _showing_back := false

func _ready() -> void:
	var state_manager := get_tree().get_first_node_in_group("state_manager")
	if state_manager != null:
		_is_outfit_2 = state_manager.has_changed_clothes
	_apply_sprite_texture()

func _physics_process(delta: float) -> void:
	mc.update(delta)
	_update_sprite_facing()

func is_outfit_2() -> bool:
	return _is_outfit_2

func set_outfit_2(value: bool) -> void:
	_is_outfit_2 = value
	_apply_sprite_texture()

func _update_sprite_facing() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var to_camera := camera.global_position - player_sprite.global_position
	if to_camera.length_squared() == 0.0:
		return
	var sprite_front := player_sprite.global_transform.basis.z.normalized()
	var showing_back := sprite_front.dot(to_camera.normalized()) < 0.0
	if showing_back != _showing_back:
		_showing_back = showing_back
		_apply_sprite_texture()

func _apply_sprite_texture() -> void:
	var texture: Texture2D
	if _is_outfit_2:
		texture = AnimationManager.PLAYER_2_BACK_TEXTURE if _showing_back else AnimationManager.PLAYER_2_TEXTURE
	else:
		texture = AnimationManager.PLAYER_1_BACK_TEXTURE if _showing_back else AnimationManager.PLAYER_1_TEXTURE
	player_sprite.sprite_frames.set_frame(player_sprite.animation, player_sprite.frame, texture)
	var sprite_material := player_sprite.material_override as StandardMaterial3D
	if sprite_material != null:
		sprite_material.albedo_texture = texture
