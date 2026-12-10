class_name Closet extends Interactable

# Signals
signal change_clothes_requested

# Nodes
var animation_manager: AnimationManager


func _ready() -> void:
	animation_manager = get_tree().get_first_node_in_group("animation_manager")
	if animation_manager == null:
		push_warning("AnimationManager group is missing")
		return
	change_clothes_requested.connect(animation_manager.change_player_sprite)

func change_clothes() -> void:
	if animation_manager == null:
		return
	var action := Callable(self, "_change_clothes_after_open")
	var audio_manager := get_tree().get_first_node_in_group("audio_manager")
	if audio_manager != null:
		await audio_manager.play_open_close(AudioManager.DOOR_OPEN, AudioManager.DOOR_CLOSE, action)
	else:
		await action.call()

func _change_clothes_after_open() -> void:
	change_clothes_requested.emit()
	await animation_manager.fade_out_finished

func is_player_changed() -> bool:
	var player_sprite := get_tree().get_first_node_in_group("player_sprite")
	return player_sprite != null and player_sprite.sprite_frames.get_frame_texture(player_sprite.animation, player_sprite.frame) == AnimationManager.PLAYER_2_TEXTURE
