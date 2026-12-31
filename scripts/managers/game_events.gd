extends Node #Singleton Autoload

@warning_ignore_start("unused_signal")

signal start_requested(day: int)
signal play_started(day: int)
signal interaction_requested(target: StaticBody3D)
signal object_interacted
signal footstep
signal ui_select
signal ui_click

signal scene_requested(path: String)
signal scene_exiting(path: String, keep_music: bool)
signal scene_entered(path: String, keep_music: bool)
signal return_to_menu_requested(advance_day: bool)
signal menu_shown(day: int, completed: bool)
signal menu_hidden
signal menu_backdrop_changed(day: int, completed: bool)
signal menu_entered(duration: float)
signal menu_transition_started
signal game_exit_requested

signal fade_in_requested
signal fade_out_requested
signal fade_in_finished
signal fade_out_finished
signal fade_out_started(duration: float)
signal transition_changed(active: bool)
signal open_close_requested(opening: AudioStream, closing: AudioStream)

signal meal_consumed
signal clothes_change_applied
signal outfit_changed(changed: bool)
signal evening_started
signal player_position_requested(position: Vector3)
signal conversation_requested
signal conversation_staged(position: Vector3)
signal day_advance_requested

signal diary_requested
signal diary_visibility_changed(open: bool)
signal diary_page_turn
signal diary_scribble
signal diary_read
signal diary_closed
signal diary_reset_requested
signal ending_requested
signal ending_started
signal ending_finished

@warning_ignore_restore("unused_signal")
