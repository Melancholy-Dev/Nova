class_name StateManager extends Node

# Variables
var current_day: int:
	get:
		return SaveManager.get_current_day()
	set(value):
		SaveManager.set_current_day(value)
var play_day: int:
	get:
		return SaveManager.get_play_day()
var game_completed: bool:
	get:
		return SaveManager.get_game_completed()
	set(value):
		SaveManager.set_game_completed(value)
var is_evening := false
var has_eaten := false
var has_eaten_dinner := false
var has_changed_clothes := false
var has_read_diary := false


func _ready() -> void:
	GameEvents.play_started.connect(begin_play)
	GameEvents.day_advance_requested.connect(advance_day)
	GameEvents.menu_transition_started.connect(_end_replay)
	GameEvents.meal_consumed.connect(_on_meal_consumed)
	GameEvents.clothes_change_applied.connect(_on_clothes_change_applied)
	GameEvents.evening_started.connect(_on_evening_started)
	GameEvents.diary_read.connect(_on_diary_read)

func _on_meal_consumed() -> void:
	if is_evening:
		has_eaten_dinner = true
	else:
		has_eaten = true

func _on_clothes_change_applied() -> void:
	has_changed_clothes = not has_changed_clothes
	GameEvents.outfit_changed.emit(has_changed_clothes)

func _on_evening_started() -> void:
	is_evening = true

func _on_diary_read() -> void:
	has_read_diary = true

func is_player_dressed() -> bool:
	return has_changed_clothes

func is_final_day() -> bool:
	return play_day == SaveManager.LAST_DAY

func can_leave_home() -> bool:
	return not is_final_day() and not is_evening and has_eaten and is_player_dressed()

func can_open_diary() -> bool:
	return is_evening or is_final_day()

func can_sleep() -> bool:
	return is_evening and has_eaten_dinner and not has_changed_clothes and has_read_diary

func start_day() -> void:
	is_evening = false
	has_eaten = false
	has_eaten_dinner = false
	has_changed_clothes = false
	has_read_diary = false

func begin_play(day: int) -> void:
	SaveManager.replay_day = day
	if day == 0 and game_completed:
		SaveManager.restart_game()
	start_day()

func _end_replay() -> void:
	SaveManager.replay_day = 0

func advance_day() -> void:
	if SaveManager.replay_day != 0:
		return
	if current_day < SaveManager.LAST_DAY and current_day > 0:
		current_day += 1
	elif current_day == SaveManager.LAST_DAY:
		game_completed = true
	start_day()
