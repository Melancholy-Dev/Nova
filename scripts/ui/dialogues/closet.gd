class_name Closet extends Interactable

# Signals
signal change_clothes_requested

func _ready() -> void:
	var animation_manager := get_tree().get_first_node_in_group("animation_manager")
	if animation_manager == null:
		push_warning("AnimationManager group is missing")
		return
	change_clothes_requested.connect(animation_manager.change_player_sprite)

func change_clothes() -> void:
	change_clothes_requested.emit()

func is_player_changed() -> bool:
	var player_sprite := get_tree().get_first_node_in_group("player_sprite")
	return player_sprite != null and player_sprite.sprite_frames.get_frame_texture(player_sprite.animation, player_sprite.frame) == AnimationManager.PLAYER_2_TEXTURE
