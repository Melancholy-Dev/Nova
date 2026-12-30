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
var _active_dialogues := 0
var _game_active := false
var _transition_active := false
var _diary_open := false
var _ending := false


func _ready() -> void:
	GameEvents.scene_entered.connect(_on_scene_entered)
	GameEvents.menu_shown.connect(_on_menu_shown)
	GameEvents.transition_changed.connect(_on_transition_changed)
	GameEvents.diary_visibility_changed.connect(_on_diary_visibility_changed)
	GameEvents.ending_started.connect(_on_ending_started)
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
	hide()

func _input(event: InputEvent) -> void:
	if not event is InputEventKey:
		return
	var key_event := event as InputEventKey
	if key_event.keycode != KEY_ESCAPE or not key_event.pressed or key_event.echo:
		return
	if not _game_active or _ending or _transition_active:
		return
	if _diary_open and SaveManager.get_current_day() == SaveManager.LAST_DAY:
		return
	if not get_tree().paused and _active_dialogues > 0:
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
	GameEvents.return_to_menu_requested.emit(false)

func _on_scene_entered(_path: String, _keep_music: bool) -> void:
	_game_active = true

func _on_menu_shown(_day: int, _completed: bool) -> void:
	_game_active = false
	_ending = false

func _on_transition_changed(active: bool) -> void:
	_transition_active = active

func _on_diary_visibility_changed(open: bool) -> void:
	_diary_open = open

func _on_ending_started() -> void:
	_ending = true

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
	GameEvents.ui_select.emit()

func _play_ui_click() -> void:
	GameEvents.ui_click.emit()
