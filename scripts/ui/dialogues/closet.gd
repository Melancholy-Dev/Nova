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
	if animation_manager == null or (state_manager != null and state_manager.is_final_day() and not state_manager.is_evening):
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
	if state_manager != null:
		state_manager.has_changed_clothes = not state_manager.has_changed_clothes

func is_player_changed() -> bool:
	return state_manager != null and state_manager.has_changed_clothes
