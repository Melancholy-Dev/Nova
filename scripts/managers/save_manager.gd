extends Node # Singleton autoload

# Variables
var current_day := 1
var game_completed := false
var day_selection_unlocked := false
var replay_day := 0
var settings: Dictionary = {}
const SAVE_PATH := "user://save.json"
const LAST_DAY := 7


func _enter_tree() -> void:
	_load()

func get_current_day() -> int:
	return current_day

func get_play_day() -> int:
	return replay_day if replay_day != 0 else current_day

func get_game_completed() -> bool:
	return game_completed

func get_setting(key: String, default_value: Variant) -> Variant:
	return settings.get(key, default_value)

func set_setting(key: String, value: Variant) -> void:
	settings[key] = value
	_write()

func reset_settings() -> void:
	settings.clear()
	_write()

func set_current_day(day: int) -> void:
	current_day = clampi(day, 1, LAST_DAY)
	_write()

func set_game_completed(completed: bool) -> void:
	game_completed = completed
	if completed:
		day_selection_unlocked = true
	_write()

func restart_game() -> void:
	current_day = 1
	game_completed = false
	_write()

func _load() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("Could not read save file: %s" % SAVE_PATH)
		return
	var data: Variant = JSON.parse_string(file.get_as_text())
	if typeof(data) != TYPE_DICTIONARY:
		push_warning("Save file is not a valid JSON object")
		return
	var saved_day: Variant = data.get("current_day", 1)
	if typeof(saved_day) == TYPE_INT or typeof(saved_day) == TYPE_FLOAT:
		current_day = clampi(int(saved_day), 1, LAST_DAY)
	var saved_game_completed: Variant = data.get("game_completed", false)
	if typeof(saved_game_completed) == TYPE_BOOL:
		game_completed = saved_game_completed
	day_selection_unlocked = data.get("day_selection_unlocked", false) == true or game_completed
	var saved_settings: Variant = data.get("settings", {})
	if typeof(saved_settings) == TYPE_DICTIONARY:
		settings = saved_settings

func _write() -> void:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Could not write save file: %s" % SAVE_PATH)
		return
	file.store_string(JSON.stringify({
		"current_day": current_day,
		"game_completed": game_completed,
		"day_selection_unlocked": day_selection_unlocked,
		"settings": settings,
	}, "\t"))
	file.close()
