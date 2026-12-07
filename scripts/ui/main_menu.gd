class_name MainMenu extends Control

# Signals
signal start_requested

# Nodes
@export var start_button: Button
@export var settings_button: Button
@export var quit_button: Button
@export var settings_menu: Control
@export var settings_close_button: Button


func _ready() -> void:
	_connect_ui_audio(self)
	start_button.pressed.connect(_on_start_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	settings_close_button.pressed.connect(_on_settings_close_pressed)
	start_button.grab_focus()

func _connect_ui_audio(node: Node) -> void:
	if node is Control and node.focus_mode != Control.FOCUS_NONE:
		node.focus_entered.connect(_play_ui_select)
	if node is BaseButton:
		node.button_down.connect(_play_ui_click)
	for child in node.get_children():
		_connect_ui_audio(child)

func _play_ui_select() -> void:
	var audio_manager := get_tree().get_first_node_in_group("audio_manager")
	if audio_manager != null:
		audio_manager.play_ui_select()

func _play_ui_click() -> void:
	var audio_manager := get_tree().get_first_node_in_group("audio_manager")
	if audio_manager != null:
		audio_manager.play_ui_click()

func _on_start_pressed() -> void:
	start_requested.emit()

func _on_settings_pressed() -> void:
	settings_menu.show()
	settings_close_button.grab_focus()

func _on_settings_close_pressed() -> void:
	settings_menu.hide()
	settings_button.grab_focus()

func _on_quit_pressed() -> void:
	get_tree().quit()
