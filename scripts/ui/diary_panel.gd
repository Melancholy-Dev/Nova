class_name DiaryPanel extends Panel

# Nodes
@export var close_button: Button


func _ready() -> void:
	close_button.pressed.connect(close_diary)

func open_diary() -> void:
	var state_manager := get_tree().get_first_node_in_group("state_manager")
	if state_manager == null or not state_manager.is_evening:
		return
	state_manager.has_read_diary = true
	_set_player_enabled(false)
	show()
	close_button.grab_focus()

func close_diary() -> void:
	_set_player_enabled(true)
	hide()

func _set_player_enabled(enabled: bool) -> void:
	var player_sprite := get_tree().get_first_node_in_group("player_sprite")
	if player_sprite == null:
		return
	var player := player_sprite.get_parent() as Player
	if player != null:
		player.velocity = Vector3.ZERO
		player.set_physics_process(enabled)
