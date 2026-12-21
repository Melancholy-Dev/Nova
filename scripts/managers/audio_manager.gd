class_name AudioManager extends Node

# Files
const OBJECT_INTERACTION := preload("res://assets/audio/sounds/interactables/object_interaction.wav")
const FRIDGE_OPEN := preload("res://assets/audio/sounds/interactables/fridge/fridge_open.wav")
const FRIDGE_CLOSE := preload("res://assets/audio/sounds/interactables/fridge/fridge_close.wav")
const DOOR_OPEN := preload("res://assets/audio/sounds/interactables/door/door_open.wav")
const DOOR_CLOSE := preload("res://assets/audio/sounds/interactables/door/door_close.wav")
const UI_SELECT := preload("res://assets/audio/sounds/ui/ui_select.wav")
const UI_CLICK := preload("res://assets/audio/sounds/ui/ui_click.wav")
const RAIN_INSIDE := preload("res://assets/audio/sounds/ambience/rain/ambience_rain_inside.wav")
const RAIN_OUTSIDE := preload("res://assets/audio/sounds/ambience/rain/ambience_rain.wav")
const DIARY_PAGE_TURNS := [
	preload("res://assets/audio/sounds/interactables/diary/pages/turning_paper_1.wav"),
	preload("res://assets/audio/sounds/interactables/diary/pages/turning_paper_2.wav"),
	preload("res://assets/audio/sounds/interactables/diary/pages/turning_paper_3.wav"),
	preload("res://assets/audio/sounds/interactables/diary/pages/turning_paper_4.wav"),
]
const DIARY_SCRIBBLES := [
	preload("res://assets/audio/sounds/interactables/diary/pencil/paper_scribbling_1.wav"),
	preload("res://assets/audio/sounds/interactables/diary/pencil/paper_scribbling_2.wav"),
	preload("res://assets/audio/sounds/interactables/diary/pencil/paper_scribbling_3.wav"),
	preload("res://assets/audio/sounds/interactables/diary/pencil/paper_scribbling_4.wav"),
	preload("res://assets/audio/sounds/interactables/diary/pencil/paper_scribbling_5.wav"),
	preload("res://assets/audio/sounds/interactables/diary/pencil/paper_scribbling_6.wav"),
]
const FOOTSTEPS := [
	preload("res://assets/audio/sounds/footsteps/footsteps_1.wav"),
	preload("res://assets/audio/sounds/footsteps/footsteps_2.wav"),
	preload("res://assets/audio/sounds/footsteps/footsteps_3.wav"),
]

# Nodes
@export var music_player: AudioStreamPlayer
@export var ambient_player: AudioStreamPlayer
@export var sound_player: AudioStreamPlayer

# Variables
var music_player_volume := 0.0
var sound_player_volume := 0.0
var _footstep_index := 0
var _open_close_player: AudioStreamPlayer
var _ui_sound_player: AudioStreamPlayer
var _diary_player: AudioStreamPlayer
var _ambient_loops := false
const OPENING_SOUND_DELAY := 2.5
const CLOSING_SOUND_LEAD := 1.0
const MUSIC_BUS := "Music"
const AMBIENT_BUS := "Ambient"
const SOUND_BUS := "Sound Effects"
const AMBIENCE_VOLUME_DB := -15.0
const SCENE_AMBIENCE := {
	"res://scenes/environments/home.tscn": {
		"stream": RAIN_INSIDE,
		"loops": true,
		"volume_db": AMBIENCE_VOLUME_DB,
	},
	"res://scenes/environments/bus.tscn": {
		"stream": RAIN_INSIDE,
		"loops": true,
		"volume_db": AMBIENCE_VOLUME_DB,
	},
	"res://scenes/environments/bus_stop.tscn": {
		"stream": RAIN_OUTSIDE,
		"loops": true,
		"volume_db": AMBIENCE_VOLUME_DB,
	},
}


func _ready() -> void:
	ensure_audio_buses()
	if music_player != null:
		music_player.bus = MUSIC_BUS
	if ambient_player != null:
		ambient_player.bus = AMBIENT_BUS
	if sound_player != null:
		sound_player.bus = SOUND_BUS
	_open_close_player = AudioStreamPlayer.new()
	_open_close_player.bus = SOUND_BUS
	add_child(_open_close_player)
	_ui_sound_player = AudioStreamPlayer.new()
	_ui_sound_player.name = "UISoundPlayer"
	_ui_sound_player.bus = SOUND_BUS
	_ui_sound_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_ui_sound_player)
	_diary_player = AudioStreamPlayer.new()
	_diary_player.name = "DiarySoundPlayer"
	_diary_player.bus = SOUND_BUS
	_diary_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_diary_player)
	if ambient_player != null:
		ambient_player.finished.connect(_on_ambient_player_finished)

func ensure_audio_buses() -> void:
	_ensure_audio_bus(MUSIC_BUS)
	_ensure_audio_bus(AMBIENT_BUS)
	_ensure_audio_bus(SOUND_BUS)

func _ensure_audio_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	AudioServer.add_bus()
	var bus_index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(bus_index, bus_name)
	AudioServer.set_bus_send(bus_index, "Master")

func _on_ambient_player_finished() -> void:
	if ambient_player != null and _ambient_loops and ambient_player.stream != null:
		ambient_player.play(0.0)

func play_sound(stream: AudioStream) -> void:
	if sound_player == null:
		return
	sound_player.stop()
	sound_player.stream = stream
	sound_player.play()

func play_open_close(opening: AudioStream, closing: AudioStream, action: Callable) -> void:
	var animation_manager := get_tree().get_first_node_in_group("animation_manager") as AnimationManager
	if animation_manager == null or animation_manager.animation_player == null:
		await get_tree().create_timer(OPENING_SOUND_DELAY).timeout
		_open_close_player.stream = opening
		_open_close_player.play()
		if action.is_valid():
			await action.call()
		_open_close_player.stream = closing
		_open_close_player.play()
		return

	if action.is_valid():
		action.call()
	await get_tree().create_timer(OPENING_SOUND_DELAY).timeout
	_open_close_player.stream = opening
	_open_close_player.play()
	await animation_manager.fade_in_finished
	var animation_player := animation_manager.animation_player
	while animation_player.current_animation != &"fade_out":
		await get_tree().process_frame
	var closing_delay := maxf(
		animation_player.current_animation_length
		- animation_player.current_animation_position
		- closing.get_length()
		- CLOSING_SOUND_LEAD,
		0.0
	)
	if closing_delay > 0.0:
		await get_tree().create_timer(closing_delay).timeout
	_open_close_player.stream = closing
	_open_close_player.play()

func play_object_interaction() -> void:
	play_sound(OBJECT_INTERACTION)

func play_ui_select() -> void:
	if _ui_sound_player != null and _ui_sound_player.playing and _ui_sound_player.stream == UI_CLICK:
		return
	_play_ui_sound(UI_SELECT)

func play_ui_click() -> void:
	_play_ui_sound(UI_CLICK)

func _play_ui_sound(stream: AudioStream) -> void:
	if _ui_sound_player == null:
		return
	_ui_sound_player.stop()
	_ui_sound_player.stream = stream
	_ui_sound_player.play()

func play_footstep() -> void:
	play_sound(FOOTSTEPS[_footstep_index])
	_footstep_index = (_footstep_index + 1) % FOOTSTEPS.size()

func play_diary_turn() -> void:
	_play_diary_sound(DIARY_PAGE_TURNS.pick_random())

func play_diary_scribble() -> void:
	_play_diary_sound(DIARY_SCRIBBLES.pick_random())

func _play_diary_sound(stream: AudioStream) -> void:
	if _diary_player == null or stream == null:
		return
	_diary_player.stop()
	_diary_player.stream = stream
	_diary_player.play()

func play_ambience(stream: AudioStream, loops := true, volume_db := AMBIENCE_VOLUME_DB) -> void:
	if ambient_player == null or stream == null:
		return
	_ambient_loops = loops
	ambient_player.volume_db = volume_db
	ambient_player.stream_paused = false
	if ambient_player.stream == stream and ambient_player.playing:
		return
	ambient_player.stop()
	ambient_player.stream = stream
	ambient_player.play(0.0)

func play_scene_ambience(scene_path: String) -> void:
	var ambience: Dictionary = SCENE_AMBIENCE.get(scene_path, {})
	var stream := ambience.get("stream") as AudioStream
	var state_manager := get_tree().get_first_node_in_group("state_manager")
	if state_manager != null and state_manager.is_final_day() and stream in [RAIN_INSIDE, RAIN_OUTSIDE]:
		stream = null
	if stream == null:
		stop_ambience()
		return
	play_ambience(
		stream,
		bool(ambience.get("loops", true)),
		float(ambience.get("volume_db", AMBIENCE_VOLUME_DB))
	)

func stop_ambience() -> void:
	_ambient_loops = false
	if ambient_player == null:
		return
	ambient_player.stop()
	ambient_player.stream_paused = false
	ambient_player.stream = null
