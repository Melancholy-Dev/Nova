class_name Player extends CharacterBody3D

# Nodes
@export var mc: MovementComponent

func _ready() -> void:
	var state_manager := get_tree().get_first_node_in_group("state_manager")
	var player_sprite := get_node("AnimatedSprite3D") as AnimatedSprite3D
	if state_manager != null:
		var outfit_texture := AnimationManager.PLAYER_2_TEXTURE if state_manager.has_changed_clothes else AnimationManager.PLAYER_1_TEXTURE
		player_sprite.sprite_frames.set_frame(player_sprite.animation, player_sprite.frame, outfit_texture)
		var sprite_material := player_sprite.material_override as StandardMaterial3D
		if sprite_material != null:
			sprite_material.albedo_texture = outfit_texture

func _physics_process(delta: float) -> void:
	mc.update(delta)
