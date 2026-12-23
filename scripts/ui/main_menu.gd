class_name MainMenu extends Control

# Signals
signal start_requested
signal settings_closed

# Nodes
@export var start_button: Button
@export var settings_button: Button
@export var credits_button: Button
@export var tutorial_button: Button
@export var quit_button: Button
@export var settings_menu: Control
@export var settings_content: Control
@export var information_content: Control
@export var panel_close_button: Button
@export var submenu_panel: PanelContainer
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
var _main_menu_focus_modes: Dictionary = {}
var _silent_focus := false
var settings_only_mode := false
var _normal_textures: Array[Texture2D] = []
var game_version: String = ProjectSettings.get_setting(
	"application/config/version",
	"1.0"
)
@onready var _characters := [
	$Content/Characters/Player,
	$Content/Characters/NPCs/Character1,
	$Content/Characters/NPCs/Character2,
	$Content/Characters/NPCs/Character3,
	$Content/Characters/NPCs/Character4,
	$Content/Characters/NPCs/Character5,
	$Content/Characters/NPCs/Character6,
	$Content/Characters/Player2,
]
const HAPPY_TEXTURES := [
	preload("res://assets/characters/happy/player_happy.png"),
	preload("res://assets/characters/happy/character_1_happy.png"),
	preload("res://assets/characters/happy/character_2_happy.png"),
	preload("res://assets/characters/happy/character_3_happy.png"),
	preload("res://assets/characters/happy/character_4_happy.png"),
	preload("res://assets/characters/happy/character_5_happy.png"),
	preload("res://assets/characters/happy/character_6_happy.png"),
	preload("res://assets/characters/happy/player_2_happy.png"),
]


func _ready() -> void:
	for character in _characters:
		_normal_textures.append(character.texture)
	game_version_label.text = "v" + game_version + " - Melancholy"
	var audio_manager := get_tree().get_first_node_in_group("audio_manager")
	if audio_manager != null:
		audio_manager.ensure_audio_buses()
	start_button.pressed.connect(_on_start_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	credits_button.pressed.connect(_on_credits_pressed)
	tutorial_button.pressed.connect(_on_tutorial_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	panel_close_button.pressed.connect(_on_panel_close_pressed)
	display_option.add_item("A finestra")
	display_option.add_item("Schermo intero")
	display_option.item_selected.connect(_on_display_selected)
	var window_mode := DisplayServer.window_get_mode()
	var is_fullscreen := window_mode == DisplayServer.WINDOW_MODE_FULLSCREEN or window_mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN
	var saved_fullscreen: Variant = SaveManager.get_setting("fullscreen", null)
	if typeof(saved_fullscreen) == TYPE_BOOL:
		is_fullscreen = saved_fullscreen
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_FULLSCREEN if is_fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		)
	display_option.select(1 if is_fullscreen else 0)
	var saved_text_speed: Variant = SaveManager.get_setting("text_speed", text_speed_slider.value)
	if typeof(saved_text_speed) == TYPE_INT or typeof(saved_text_speed) == TYPE_FLOAT:
		text_speed_slider.set_value_no_signal(float(saved_text_speed))
	text_speed_slider.value_changed.connect(_on_text_speed_changed)
	_connect_volume_control(master_slider, master_value, "Master")
	_connect_volume_control(music_slider, music_value, "Music")
	_connect_volume_control(sound_slider, sound_value, "Sound Effects")
	_connect_volume_control(ambient_slider, ambient_value, "Ambient")
	_apply_text_speed(text_speed_slider.value)
	for button in [start_button, settings_button, credits_button, tutorial_button, quit_button]:
		_main_menu_focus_modes[button] = button.focus_mode
	if settings_only_mode:
		_hide_main_menu_content()
	elif is_visible_in_tree():
		focus_start_silently()
	_connect_ui_audio(self)
	var state_manager := get_tree().get_first_node_in_group("state_manager")
	if state_manager != null:
		refresh_for_day(state_manager.current_day, state_manager.game_completed)

func refresh_for_day(day: int, game_completed: bool = false) -> void:
	if game_completed:
		start_button.text = "Ricomincia"
	elif day == 1:
		start_button.text = "Inizia"
	else:
		start_button.text = "Continua"
	var npc_grid := get_node_or_null("Content/Characters/NPCs") as GridContainer
	if npc_grid == null:
		push_warning("NPC grid is missing from the main menu")
		return

	for index in range(_characters.size()):
		_characters[index].texture = HAPPY_TEXTURES[index] if game_completed else _normal_textures[index]

	var visible_npc_count := npc_grid.get_child_count() if game_completed else clampi(day - 1, 0, npc_grid.get_child_count())
	for npc_index in range(npc_grid.get_child_count()):
		var npc := npc_grid.get_child(npc_index) as CanvasItem
		if npc != null:
			npc.visible = npc_index < visible_npc_count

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
	var audio_manager := get_tree().get_first_node_in_group("audio_manager")
	if audio_manager != null:
		audio_manager.play_ui_select()

func focus_start_silently() -> void:
	_silent_focus = true
	start_button.grab_focus()
	_silent_focus = false

func _play_ui_click() -> void:
	var audio_manager := get_tree().get_first_node_in_group("audio_manager")
	if audio_manager != null:
		audio_manager.play_ui_click()

func _on_start_pressed() -> void:
	start_requested.emit()

func _on_settings_pressed() -> void:
	_refresh_volume_controls()
	_set_main_menu_buttons_focusable(false)
	_panel_return_button = settings_button
	settings_content.show()
	information_content.hide()
	settings_menu.show()
	await _center_submenu_panel()
	panel_close_button.grab_focus()

func open_settings_only() -> void:
	settings_only_mode = true
	_hide_main_menu_content()
	show()
	_on_settings_pressed()

func _hide_main_menu_content() -> void:
	get_node("Background").hide()
	get_node("Content").hide()

func close_settings_only() -> void:
	if settings_only_mode and settings_menu.visible:
		_on_panel_close_pressed()

func _on_panel_close_pressed() -> void:
	settings_menu.hide()
	settings_content.show()
	information_content.hide()
	_set_main_menu_buttons_focusable(true)
	if settings_only_mode:
		hide()
		settings_closed.emit()
		return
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
		Ringraziamenti speciali: Nova",
		credits_button
	)

func _on_tutorial_pressed() -> void:
	_show_information(
		"Tutorial",
		"Movimento: WASD / Frecce\n
		Interazione / Avanzare nei dialoghi: E, Z, Spazio, Invio, tasto sinistro del mouse\n
		Pausa: Esc",
		tutorial_button
	)

func _show_information(title: String, body: String, return_button: Button) -> void:
	_set_main_menu_buttons_focusable(false)
	_panel_return_button = return_button
	information_title.text = title
	information_text.text = body
	settings_content.hide()
	information_content.show()
	settings_menu.show()
	await _center_submenu_panel()
	panel_close_button.grab_focus()

func _center_submenu_panel() -> void:
	await get_tree().process_frame
	var panel_size := submenu_panel.get_combined_minimum_size()
	submenu_panel.size = panel_size
	submenu_panel.position = (get_viewport_rect().size - panel_size) / 2.0

func _set_main_menu_buttons_focusable(focusable: bool) -> void:
	for button in [start_button, settings_button, credits_button, tutorial_button, quit_button]:
		button.focus_mode = _main_menu_focus_modes[button] if focusable else Control.FOCUS_NONE

func _on_display_selected(index: int) -> void:
	DisplayServer.window_set_mode(
		DisplayServer.WINDOW_MODE_FULLSCREEN if index == 1 else DisplayServer.WINDOW_MODE_WINDOWED
	)
	SaveManager.set_setting("fullscreen", index == 1)

func _on_text_speed_changed(characters_per_second: float) -> void:
	_apply_text_speed(characters_per_second)
	SaveManager.set_setting("text_speed", characters_per_second)

func _apply_text_speed(characters_per_second: float) -> void:
	text_speed_value.text = "%d car/s" % roundi(characters_per_second)
	Engine.set_meta(&"dialogue_seconds_per_step", 1.0 / maxf(characters_per_second, 1.0))

func _connect_volume_control(slider: HSlider, value_label: Label, bus_name: String) -> void:
	slider.value_changed.connect(_on_volume_changed.bind(bus_name, value_label))
	_refresh_volume_control(slider, value_label, bus_name)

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
	var volume := AudioManager.DEFAULT_MASTER_VOLUME if bus_name == "Master" else AudioManager.DEFAULT_VOLUME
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
	var animation_manager := get_tree().get_first_node_in_group("animation_manager")
	if animation_manager != null:
		if animation_manager.transition_active:
			return
		for button in [start_button, settings_button, credits_button, tutorial_button, quit_button]:
			button.disabled = true
		var audio_manager := get_tree().get_first_node_in_group("audio_manager")
		if audio_manager != null:
			audio_manager.fade_out_music("", AudioManager.EXIT_FADE_SECONDS)
			audio_manager.stop_ambience()
		animation_manager.fade_in_start()
		var exit_fade := get_tree().create_timer(AudioManager.EXIT_FADE_SECONDS)
		await animation_manager.fade_in_finished
		if exit_fade.time_left > 0.0:
			await exit_fade.timeout
	get_tree().quit()
