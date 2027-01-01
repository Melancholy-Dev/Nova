class_name MainMenu extends Control

# Signals
signal settings_closed

# Nodes
@export var start_button: Button
@export var day_selection_button: Button
@export var day_selection: Control
@export var day_buttons: GridContainer
@export var day_selection_close: Button
@export var settings_button: Button
@export var credits_button: Button
@export var tutorial_button: Button
@export var quit_button: Button
@export var settings_menu: Control
@export var settings_content: Control
@export var information_content: Control
@export var panel_close_button: Button
@export var reset_button: Button
@export var reset_confirmation: Control
@export var confirm_reset_button: Button
@export var cancel_reset_button: Button
@export var display_option: OptionButton
@export var text_speed_slider: HSlider
@export var text_speed_value: Label
@export var information_title: Label
@export var information_text: Label
@export var master_slider: HSlider
@export var master_value: Label
@export var music_slider: HSlider
@export var music_value: Label
@export var sound_slider: HSlider
@export var sound_value: Label
@export var ambient_slider: HSlider
@export var ambient_value: Label
@export var game_version_label: Label
var _panel_return_button: Button

# Variables
@export var settings_only_mode := false
const DEFAULT_TEXT_SPEED := 25.0
const WEEKDAYS := ["Lunedì", "Martedì", "Mercoledì", "Giovedì", "Venerdì", "Sabato", "Domenica"]
var _main_menu_focus_modes: Dictionary = {}
var _transition_active := false
var _silent_focus := false
var _tutorial_open := false
var game_version: String = ProjectSettings.get_setting(
	"application/config/version",
	"1.0"
)

func _ready() -> void:
	if not settings_only_mode:
		InputDevices.layout_changed.connect(_on_input_layout_changed)
		game_version_label.text = "v" + game_version + " -\nMelancholy"
		start_button.pressed.connect(_on_start_pressed)
		day_selection_button.pressed.connect(_open_day_selection)
		day_selection_close.pressed.connect(_close_day_selection)
		for day in range(1, SaveManager.LAST_DAY + 1):
			var button := Button.new()
			button.custom_minimum_size = Vector2(220, 76)
			button.text = WEEKDAYS[day - 1]
			button.pressed.connect(_on_day_pressed.bind(day))
			day_buttons.add_child(button)
		_connect_ui_audio(day_selection)
		settings_button.pressed.connect(_on_settings_pressed)
		credits_button.pressed.connect(_on_credits_pressed)
		tutorial_button.pressed.connect(_on_tutorial_pressed)
		quit_button.pressed.connect(_on_quit_pressed)
	panel_close_button.pressed.connect(_on_panel_close_pressed)
	reset_button.pressed.connect(_show_reset_confirmation)
	confirm_reset_button.pressed.connect(_reset_settings)
	cancel_reset_button.pressed.connect(_cancel_reset_confirmation)
	display_option.add_item("A finestra")
	display_option.add_item("Schermo intero")
	display_option.item_selected.connect(_on_display_selected)
	text_speed_slider.value_changed.connect(_on_text_speed_changed)
	_connect_volume_control(master_slider, master_value, "Master")
	_connect_volume_control(music_slider, music_value, "Music")
	_connect_volume_control(sound_slider, sound_value, "Sound Effects")
	_connect_volume_control(ambient_slider, ambient_value, "Ambient")
	_refresh_settings_controls()
	if not settings_only_mode:
		for button in [start_button, day_selection_button, settings_button, credits_button, tutorial_button, quit_button]:
			_main_menu_focus_modes[button] = button.focus_mode
		_connect_ui_audio($Content)
		if is_visible_in_tree():
			focus_start_silently()
	_connect_ui_audio($SubMenu)
	if not settings_only_mode:
		GameEvents.menu_shown.connect(_on_menu_shown)
		GameEvents.menu_hidden.connect(hide)
		GameEvents.transition_changed.connect(_on_transition_changed)
		var state := get_tree().get_first_node_in_group("state_manager")
		if state != null:
			refresh_for_day(state.current_day, state.game_completed)

func refresh_for_day(day: int, game_completed: bool = false) -> void:
	day_selection_button.visible = SaveManager.day_selection_unlocked
	if game_completed:
		start_button.text = "Ricomincia"
	elif day == 1:
		start_button.text = "Inizia"
	else:
		start_button.text = "Continua"
	GameEvents.menu_backdrop_changed.emit(day, game_completed)

func _on_menu_shown(day: int, completed: bool) -> void:
	refresh_for_day(day, completed)
	show()
	focus_start_silently()

func _on_transition_changed(active: bool) -> void:
	_transition_active = active

func _connect_ui_audio(node: Node) -> void:
	if node is Control and node.focus_mode != Control.FOCUS_NONE:
		node.focus_entered.connect(_play_ui_select)
	if node is BaseButton:
		node.button_down.connect(_play_ui_click)
	for child in node.get_children():
		_connect_ui_audio(child)

func _play_ui_select() -> void:
	if _silent_focus:
		return
	GameEvents.ui_select.emit()

func focus_start_silently() -> void:
	_silent_focus = true
	start_button.grab_focus()
	_silent_focus = false

func _play_ui_click() -> void:
	GameEvents.ui_click.emit()

func _on_start_pressed() -> void:
	GameEvents.start_requested.emit(0)

func _open_day_selection() -> void:
	_set_main_menu_buttons_focusable(false)
	day_selection.show()
	(day_buttons.get_child(0) as Button).grab_focus()

func _close_day_selection() -> void:
	day_selection.hide()
	_set_main_menu_buttons_focusable(true)
	day_selection_button.grab_focus()

func _on_day_pressed(day: int) -> void:
	if _transition_active:
		return
	_close_day_selection()
	GameEvents.start_requested.emit(day)

func _on_settings_pressed() -> void:
	_refresh_settings_controls()
	if not settings_only_mode:
		_set_main_menu_buttons_focusable(false)
		_panel_return_button = settings_button
	settings_content.show()
	information_content.hide()
	settings_menu.show()
	panel_close_button.grab_focus()

func open_settings_only() -> void:
	settings_only_mode = true
	show()
	_on_settings_pressed()

func close_settings_only() -> void:
	if settings_only_mode and settings_menu.visible:
		if reset_confirmation.visible:
			_cancel_reset_confirmation()
		else:
			_on_panel_close_pressed()

func _unhandled_input(event: InputEvent) -> void:
	if settings_only_mode or not event.is_action_pressed("ui_cancel"):
		return
	if day_selection.is_visible_in_tree():
		_close_day_selection()
		get_viewport().set_input_as_handled()
	elif reset_confirmation.is_visible_in_tree():
		_cancel_reset_confirmation()
		get_viewport().set_input_as_handled()

func _show_reset_confirmation() -> void:
	settings_content.hide()
	panel_close_button.hide()
	reset_confirmation.show()
	cancel_reset_button.grab_focus()

func _cancel_reset_confirmation() -> void:
	reset_confirmation.hide()
	settings_content.show()
	panel_close_button.show()
	reset_button.grab_focus()

func _reset_settings() -> void:
	SaveManager.reset_settings()
	var default_mode: DisplayServer.WindowMode = ProjectSettings.get_setting("display/window/size/mode", DisplayServer.WINDOW_MODE_FULLSCREEN)
	DisplayServer.window_set_mode(default_mode)
	_refresh_settings_controls()
	_cancel_reset_confirmation()

func _on_panel_close_pressed() -> void:
	_tutorial_open = false
	settings_menu.hide()
	settings_content.show()
	information_content.hide()
	if settings_only_mode:
		hide()
		settings_closed.emit()
		return
	_set_main_menu_buttons_focusable(true)
	if is_instance_valid(_panel_return_button):
		_panel_return_button.grab_focus()

func _on_credits_pressed() -> void:
	_show_information(
		"Crediti",
		"Gioco a cura di: Melancholy\n
		Programmazione: Melancholy\n
		Narrativa e scrittura: Melancholy\n
		Disegni e modelli 3D: Melancholy\n
		Level design: Melancholy\n
		Suoni: Melancholy, Alessandro Cellamare\n
		Musica: Alessandro Cellamare\n
		Localizzazione: Melancholy\n
		Ringraziamenti speciali: Nova",
		credits_button
	)

func _on_tutorial_pressed() -> void:
	_show_information("Tutorial", _tutorial_text(), tutorial_button)
	_tutorial_open = true

func _on_input_layout_changed() -> void:
	if _tutorial_open and is_visible_in_tree() and information_content.is_visible_in_tree():
		information_text.text = _tutorial_text()

func _tutorial_text() -> String:
	var interact := ""
	var pause := ""
	match InputDevices.layout:
		InputDevices.Layout.KEYBOARD:
			return "Movimento:\nWASD / Frecce\n\nInterazione:\nE, Z, Spazio, Invio, Click sinistro\n\nPausa:\nEsc"
		InputDevices.Layout.PLAYSTATION:
			interact = "Croce, Quadrato, Cerchio, R2"
			pause = "Options"
		InputDevices.Layout.XBOX:
			interact = "A, X, B, RT"
			pause = "Menu"
		InputDevices.Layout.NINTENDO:
			interact = "B, Y, A, ZR"
			pause = "+"
		_:
			interact = "Pulsanti frontali inferiore, sinistro, destro / grilletto destro"
			pause = "Start"
	return "Movimento:\nD-pad / levetta sinistra\n\nInterazione:\n%s\n\nPausa:\n%s" % [interact, pause]

func _show_information(title: String, body: String, return_button: Button) -> void:
	_tutorial_open = false
	_set_main_menu_buttons_focusable(false)
	_panel_return_button = return_button
	information_title.text = title
	information_text.text = body
	settings_content.hide()
	information_content.show()
	settings_menu.show()
	panel_close_button.grab_focus()

func _set_main_menu_buttons_focusable(focusable: bool) -> void:
	for button in [start_button, day_selection_button, settings_button, credits_button, tutorial_button, quit_button]:
		button.focus_mode = _main_menu_focus_modes[button] if focusable else Control.FOCUS_NONE

func _on_display_selected(index: int) -> void:
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if index == 1 else DisplayServer.WINDOW_MODE_WINDOWED
	)
	SaveManager.set_setting("fullscreen", index == 1)

func _on_text_speed_changed(characters_per_second: float) -> void:
	_apply_text_speed(characters_per_second)
	SaveManager.set_setting("text_speed", characters_per_second)

func _refresh_settings_controls() -> void:
	var window_mode := DisplayServer.window_get_mode()
	var is_fullscreen := window_mode == DisplayServer.WINDOW_MODE_FULLSCREEN or window_mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	var saved_fullscreen: Variant = SaveManager.get_setting("fullscreen", null)
	if typeof(saved_fullscreen) == TYPE_BOOL and saved_fullscreen != is_fullscreen:
		is_fullscreen = saved_fullscreen
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if is_fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)
	display_option.select(1 if is_fullscreen else 0)
	var saved_text_speed: Variant = SaveManager.get_setting("text_speed", DEFAULT_TEXT_SPEED)
	if typeof(saved_text_speed) != TYPE_INT and typeof(saved_text_speed) != TYPE_FLOAT:
		saved_text_speed = DEFAULT_TEXT_SPEED
	text_speed_slider.set_value_no_signal(float(saved_text_speed))
	_apply_text_speed(text_speed_slider.value)
	_refresh_volume_controls()

func _apply_text_speed(characters_per_second: float) -> void:
	text_speed_value.text = "%d car/s" % roundi(characters_per_second)
	Engine.set_meta(&"dialogue_seconds_per_step", 1.0 / maxf(characters_per_second, 1.0))

func _connect_volume_control(slider: HSlider, value_label: Label, bus_name: String) -> void:
	slider.value_changed.connect(_on_volume_changed.bind(bus_name, value_label))

func _refresh_volume_controls() -> void:
	_refresh_volume_control(master_slider, master_value, "Master")
	_refresh_volume_control(music_slider, music_value, "Music")
	_refresh_volume_control(sound_slider, sound_value, "Sound Effects")
	_refresh_volume_control(ambient_slider, ambient_value, "Ambient")

func _refresh_volume_control(slider: HSlider, value_label: Label, bus_name: String) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index < 0:
		push_warning("Audio bus not found: %s" % bus_name)
		return
	var setting_key := "volume_" + bus_name.to_lower().replace(" ", "_")
	var volume := float(AudioManager.DEFAULT_BUS_VOLUMES[bus_name])
	var saved_volume: Variant = SaveManager.get_setting(setting_key, volume)
	if typeof(saved_volume) == TYPE_INT or typeof(saved_volume) == TYPE_FLOAT:
		volume = float(saved_volume)
	slider.set_value_no_signal(clampf(volume, slider.min_value, slider.max_value))
	_update_volume_label(slider.value, value_label)
	AudioManager.set_bus_volume(bus_name, slider.value)

func _on_volume_changed(value: float, bus_name: String, value_label: Label) -> void:
	AudioManager.set_bus_volume(bus_name, value)
	_update_volume_label(value, value_label)
	SaveManager.set_setting("volume_" + bus_name.to_lower().replace(" ", "_"), value)

func _update_volume_label(value: float, value_label: Label) -> void:
	value_label.text = "%d%%" % roundi(value * 100.0)

func _on_quit_pressed() -> void:
	if _transition_active:
		return
	for button in [start_button, day_selection_button, settings_button, credits_button, tutorial_button, quit_button]:
		button.disabled = true
	GameEvents.game_exit_requested.emit()
	GameEvents.fade_in_requested.emit()
	var exit_fade := get_tree().create_timer(AudioManager.EXIT_FADE_SECONDS)
	await GameEvents.fade_in_finished
	if exit_fade.time_left > 0.0:
		await exit_fade.timeout
	get_tree().quit()
