class_name PauseMenu extends CanvasLayer

# Nodes
@export var pause_panel: PanelContainer
@export var resume_button: Button
@export var settings_button: Button
@export var main_menu_button: Button
@export var confirmation_panel: PanelContainer
@export var confirm_return_button: Button
@export var cancel_return_button: Button
@export var settings_host: MainMenu
@export var background_shade: ColorRect

# Variables
var _scene_manager: SceneManager
var _animation_manager: AnimationManager
var _audio_manager: AudioManager
var _active_dialogues := 0


func _ready() -> void:
	_scene_manager = get_tree().get_first_node_in_group("scene_manager")
	_animation_manager = get_tree().get_first_node_in_group("animation_manager")
	_audio_manager = get_tree().get_first_node_in_group("audio_manager")
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	_connect_ui_audio(pause_panel)
	_connect_ui_audio(confirmation_panel)
	resume_button.pressed.connect(_resume_game)
	settings_button.pressed.connect(_open_settings)
	main_menu_button.pressed.connect(_show_return_confirmation)
	confirm_return_button.pressed.connect(_return_to_main_menu)
	cancel_return_button.pressed.connect(_cancel_return_to_main_menu)
	settings_host.settings_closed.connect(_on_settings_closed)
	visible = false

func _input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if key_event.keycode != KEY_ESCAPE or not key_event.pressed or key_event.echo:
		return
	if not _has_active_game_scene():
		return
	if _scene_manager != null and _scene_manager.ending_screen.visible:
		return
	var diary := get_tree().get_first_node_in_group("diary_panel")
	if diary != null and diary.visible:
		var state := get_tree().get_first_node_in_group("state_manager")
		if state != null and state.is_final_day():
			return
	if not get_tree().paused and _active_dialogues > 0:
		return
	if _animation_manager != null and _animation_manager.transition_active:
		return
	get_viewport().set_input_as_handled()
	if not get_tree().paused:
		_open_pause_menu()
	elif settings_host.visible:
		settings_host.close_settings_only()
	elif confirmation_panel.visible:
		_cancel_return_to_main_menu()
	else:
		_resume_game()

func _has_active_game_scene() -> bool:
	return _scene_manager != null and _scene_manager.world.get_child_count() > 0

func _open_pause_menu() -> void:
	pause_panel.show()
	confirmation_panel.hide()
	settings_host.hide()
	show()
	get_tree().paused = true
	resume_button.grab_focus()

func _resume_game() -> void:
	get_tree().paused = false
	hide()

func _open_settings() -> void:
	pause_panel.hide()
	background_shade.hide()
	settings_host.open_settings_only()

func _on_settings_closed() -> void:
	if get_tree().paused:
		background_shade.show()
		pause_panel.show()
		settings_button.grab_focus()

func _show_return_confirmation() -> void:
	pause_panel.hide()
	confirmation_panel.show()
	cancel_return_button.grab_focus()

func _cancel_return_to_main_menu() -> void:
	confirmation_panel.hide()
	pause_panel.show()
	main_menu_button.grab_focus()

func _return_to_main_menu() -> void:
	get_tree().paused = false
	hide()
	if _scene_manager != null:
		_scene_manager.abandon_to_main_menu()

func _on_dialogue_started(_resource: DialogueResource) -> void:
	_active_dialogues += 1

func _on_dialogue_ended(_resource: DialogueResource) -> void:
	_active_dialogues = maxi(0, _active_dialogues - 1)

func _connect_ui_audio(node: Node) -> void:
	if node is Control and node.focus_mode != Control.FOCUS_NONE:
		node.focus_entered.connect(_play_ui_select)
	if node is BaseButton:
		node.button_down.connect(_play_ui_click)
	for child in node.get_children():
		_connect_ui_audio(child)

func _play_ui_select() -> void:
	if _audio_manager != null:
		_audio_manager.play_ui_select()

func _play_ui_click() -> void:
	if _audio_manager != null:
		_audio_manager.play_ui_click()
