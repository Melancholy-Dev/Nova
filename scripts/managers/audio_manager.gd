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
const FOOTSTEP_VOLUME_DB := -1.5

# Variables
var sound_player: AudioStreamPlayer
var _footstep_index := 0
var _open_close_player: AudioStreamPlayer
var _ui_sound_player: AudioStreamPlayer
var _diary_sound_player: AudioStreamPlayer
var _layers: Dictionary = {}
var _resume_track := ""
var _resume_position := 0.0
const OPENING_SOUND_DELAY := 2.5
const CLOSING_SOUND_LEAD := 1.0
const MUSIC_BUS := "Music"
const AMBIENT_BUS := "Ambient"
const SOUND_BUS := "Sound Effects"
const DEFAULT_BUS_VOLUMES := {"Master": 1.0, MUSIC_BUS: 0.5, AMBIENT_BUS: 1.0, SOUND_BUS: 0.75}
const MUSIC_GAIN_DB := -3.0
const AMBIENT_GAIN_DB := 0.0
const SOUND_GAIN_DB := 0.0
const BUS_GAIN_DB := {MUSIC_BUS: MUSIC_GAIN_DB, AMBIENT_BUS: AMBIENT_GAIN_DB, SOUND_BUS: SOUND_GAIN_DB}
const AMBIENCE_VOLUME_DB := -12.0
const HOME_SCENE := "res://scenes/environments/home.tscn"
const BUS_STOP_SCENE := "res://scenes/environments/bus_stop.tscn"
const BUS_SCENE := "res://scenes/environments/bus.tscn"
const MUSIC_ROOT := "res://assets/audio/music/"
const DIARY_TRACK := "diary"
const FADE_SECONDS := 3.0
const EXIT_FADE_SECONDS := 3.5
const TRANSITION_SILENCE_SECONDS := 0.4
const LOOP_FADE_SECONDS := 1.5
const MUSIC_LOOP_FADE_SECONDS := 0.15
const SILENT_DB := -80.0


func _ready() -> void:
	GameEvents.object_interacted.connect(play_object_interaction)
	GameEvents.footstep.connect(play_footstep)
	GameEvents.ui_select.connect(play_ui_select)
	GameEvents.ui_click.connect(play_ui_click)
	GameEvents.diary_page_turn.connect(play_diary_page_turn)
	GameEvents.diary_scribble.connect(play_diary_scribble)
	GameEvents.open_close_requested.connect(_play_open_close)
	GameEvents.menu_entered.connect(play_menu_music)
	GameEvents.menu_entered.connect(play_menu_ambience)
	GameEvents.menu_transition_started.connect(_on_menu_transition_started)
	GameEvents.scene_exiting.connect(_on_scene_exiting)
	GameEvents.scene_entered.connect(_on_scene_entered)
	GameEvents.conversation_requested.connect(_on_conversation_requested)
	GameEvents.conversation_staged.connect(_on_conversation_staged)
	GameEvents.diary_visibility_changed.connect(_on_diary_visibility_changed)
	GameEvents.diary_closed.connect(_on_diary_closed)
	GameEvents.game_exit_requested.connect(_on_game_exit_requested)
	ensure_audio_buses()
	sound_player = AudioStreamPlayer.new()
	sound_player.name = "Sound"
	sound_player.bus = SOUND_BUS
	add_child(sound_player)
	_open_close_player = AudioStreamPlayer.new()
	_open_close_player.bus = SOUND_BUS
	add_child(_open_close_player)
	_ui_sound_player = AudioStreamPlayer.new()
	_ui_sound_player.name = "UISoundPlayer"
	_ui_sound_player.bus = SOUND_BUS
	_ui_sound_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_ui_sound_player)
	_diary_sound_player = AudioStreamPlayer.new()
	_diary_sound_player.name = "DiarySoundPlayer"
	_diary_sound_player.bus = SOUND_BUS
	_diary_sound_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_diary_sound_player)

func ensure_audio_buses() -> void:
	_ensure_audio_bus(MUSIC_BUS)
	_ensure_audio_bus(AMBIENT_BUS)
	_ensure_audio_bus(SOUND_BUS)

static func set_bus_volume(bus_name: String, volume: float) -> void:
	var bus_index := AudioServer.get_bus_index(bus_name)
	if bus_index >= 0:
		AudioServer.set_bus_volume_db(bus_index, linear_to_db(maxf(volume, 0.0001)) + float(BUS_GAIN_DB.get(bus_name, 0.0)))

func _ensure_audio_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) >= 0:
		return
	AudioServer.add_bus()
	var bus_index := AudioServer.bus_count - 1
	AudioServer.set_bus_name(bus_index, bus_name)
	AudioServer.set_bus_send(bus_index, "Master")

func play_sound(stream: AudioStream, volume_db := 0.0) -> void:
	if sound_player == null:
		return
	sound_player.stop()
	sound_player.volume_db = volume_db
	sound_player.stream = stream
	sound_player.play()

func _play_open_close(opening: AudioStream, closing: AudioStream) -> void:
	await get_tree().create_timer(OPENING_SOUND_DELAY, false).timeout
	_open_close_player.stream = opening
	_open_close_player.play()
	var fade_duration: float = await GameEvents.fade_out_started
	var closing_delay := maxf(fade_duration - closing.get_length() - CLOSING_SOUND_LEAD, 0.0)
	if closing_delay > 0.0:
		await get_tree().create_timer(closing_delay, false).timeout
	_open_close_player.stream = closing
	_open_close_player.play()

func _on_menu_transition_started() -> void:
	fade_out_music(menu_track())
	stop_ambience()

func _on_scene_exiting(path: String, keep_music: bool) -> void:
	if not keep_music:
		fade_out_music(music_track(path, SaveManager.get_current_day()))
	stop_ambience()

func _on_scene_entered(path: String, keep_music: bool) -> void:
	if not keep_music:
		play_scene_music(path)
	play_scene_ambience(path)

func _on_conversation_requested() -> void:
	fade_out_music(music_track(BUS_SCENE, SaveManager.get_current_day(), true))
	stop_ambience()

func _on_conversation_staged(_position: Vector3) -> void:
	play_scene_music(BUS_SCENE, true)
	play_scene_ambience(BUS_SCENE)

func _on_diary_visibility_changed(open: bool) -> void:
	if open:
		play_diary_music()

func _on_diary_closed() -> void:
	play_scene_music(HOME_SCENE)

func _on_game_exit_requested() -> void:
	fade_out_music("", EXIT_FADE_SECONDS)
	stop_ambience()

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
	play_sound(FOOTSTEPS[_footstep_index], FOOTSTEP_VOLUME_DB)
	_footstep_index = (_footstep_index + 1) % FOOTSTEPS.size()

func play_diary_page_turn() -> void:
	_play_diary_sound(DIARY_PAGE_TURNS.pick_random())

func play_diary_scribble() -> void:
	_play_diary_sound(DIARY_SCRIBBLES.pick_random())

func _play_diary_sound(stream: AudioStream) -> void:
	if _diary_sound_player == null or stream == null:
		return
	_diary_sound_player.stop()
	_diary_sound_player.stream = stream
	_diary_sound_player.play()

static func music_track(scene_path: String, day: int, conversation := false) -> String:
	if day < 1 or day > 7:
		return ""
	match scene_path:
		HOME_SCENE:
			return "home/home_%d" % ceili(day / 2.0)
		BUS_STOP_SCENE, BUS_SCENE:
			if day > 6:
				return ""
			if scene_path == BUS_SCENE and conversation:
				return "bus/bus_%d" % [1, 1, 2, 2, 3, 4][day - 1]
			return "bus_stop/bus_stop_%d" % ceili(day / 2.0)
	return ""

func menu_track() -> String:
	return DIARY_TRACK if SaveManager.get_game_completed() else "main_menu"

func play_menu_music(duration := FADE_SECONDS) -> void:
	_play_music(menu_track(), duration)

func play_menu_ambience(duration := FADE_SECONDS) -> void:
	var rain: AudioStream = null if SaveManager.get_game_completed() else RAIN_OUTSIDE
	_set_layer(&"rain", rain, AMBIENT_BUS, AMBIENCE_VOLUME_DB, false, duration)

func fade_out_music(next_track := "", duration := FADE_SECONDS) -> void:
	var current: Dictionary = _layers.get(&"music", {})
	_resume_track = ""
	if current.is_empty():
		return
	if current.source.resource_path == MUSIC_ROOT + next_track + ".wav":
		_resume_track = next_track
		_resume_position = fposmod(current.player.get_playback_position() + duration + TRANSITION_SILENCE_SECONDS, current.source.get_length())
	_set_layer(&"music", null, MUSIC_BUS, 0.0, false, duration)

func play_diary_music() -> void:
	_play_music(DIARY_TRACK)

func play_scene_music(scene_path: String, conversation := false) -> void:
	var track := music_track(scene_path, SaveManager.get_current_day(), conversation)
	if not track.is_empty():
		_play_music(track)

func _play_music(track: String, duration := FADE_SECONDS) -> void:
	var stream := load(MUSIC_ROOT + track + ".wav") as AudioStream
	if stream != null:
		var start_at := _resume_position if track == _resume_track else 0.0
		_resume_track = ""
		if start_at + duration + MUSIC_LOOP_FADE_SECONDS >= stream.get_length():
			start_at = 0.0
		_set_layer(&"music", stream, MUSIC_BUS, 0.0, false, duration, start_at)

func play_scene_ambience(scene_path: String) -> void:
	var rain: AudioStream = null
	if SaveManager.get_current_day() == SaveManager.LAST_DAY:
		_set_layer(&"rain", null, AMBIENT_BUS, AMBIENCE_VOLUME_DB)
		return
	if scene_path in [HOME_SCENE, BUS_SCENE]:
		rain = RAIN_INSIDE
	elif scene_path == BUS_STOP_SCENE:
		rain = RAIN_OUTSIDE
	_set_layer(&"rain", rain, AMBIENT_BUS, AMBIENCE_VOLUME_DB)

func stop_ambience() -> void:
	_set_layer(&"rain", null, AMBIENT_BUS, AMBIENCE_VOLUME_DB)

func _set_layer(layer: StringName, stream: AudioStream, bus: String, level_db: float, restart := false, duration := FADE_SECONDS, start_at := 0.0) -> void:
	var current: Dictionary = _layers.get(layer, {})
	if not restart and current.get("source") == stream:
		return
	var overlap := 0.0
	if stream != null:
		var loop_fade := MUSIC_LOOP_FADE_SECONDS if bus == MUSIC_BUS else LOOP_FADE_SECONDS
		overlap = minf(loop_fade, stream.get_length() * 0.5)
	var fade_seconds := overlap if restart else duration
	var pause_mode := Tween.TWEEN_PAUSE_PROCESS if bus == MUSIC_BUS else Tween.TWEEN_PAUSE_STOP
	if stream != null:
		fade_seconds = minf(fade_seconds, stream.get_length() * 0.5)
	if not current.is_empty():
		current.tween.kill()
		var old_player: AudioStreamPlayer = current.player
		var fade_out := create_tween().set_pause_mode(pause_mode)
		fade_out.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		var remaining := old_player.stream.get_length() - old_player.get_playback_position()
		fade_out.tween_property(old_player, "volume_linear", 0.0, minf(fade_seconds, maxf(remaining - 0.02, 0.01)))
		fade_out.finished.connect(old_player.queue_free)
	_layers.erase(layer)
	if stream == null:
		return

	var player := AudioStreamPlayer.new()
	player.process_mode = Node.PROCESS_MODE_ALWAYS if bus == MUSIC_BUS else Node.PROCESS_MODE_PAUSABLE
	player.bus = bus
	player.volume_db = SILENT_DB
	player.stream = stream
	add_child(player)
	player.play(start_at)
	var tween := create_tween().set_pause_mode(pause_mode)
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(player, "volume_linear", db_to_linear(level_db), fade_seconds)
	tween.tween_interval(maxf(stream.get_length() - start_at - overlap - fade_seconds, 0.0))
	tween.tween_callback(_set_layer.bind(layer, stream, bus, level_db, true))
	_layers[layer] = {"source": stream, "player": player, "tween": tween}
