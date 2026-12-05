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
	start_button.pressed.connect(_on_start_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	settings_close_button.pressed.connect(_on_settings_close_pressed)
	start_button.grab_focus()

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
