class_name SceneManager extends Node

# Nodes
@export var world: Node3D
@export var ending_screen: ColorRect
@export var ending_video: VideoStreamPlayer

# Variables
const HOME_SCENE_PATH := "res://scenes/environments/home.tscn"
var _scene_transition_pending := false
var _transition_active := false


func _ready() -> void:
	GameEvents.start_requested.connect(_on_start_requested)
	GameEvents.scene_requested.connect(change_scene)
	GameEvents.return_to_menu_requested.connect(_transition_to_main_menu)
	GameEvents.ending_requested.connect(_play_ending)
	GameEvents.transition_changed.connect(_on_transition_changed)
	_start_menu.call_deferred()

func _start_menu() -> void:
	GameEvents.menu_entered.emit(AudioManager.FADE_SECONDS)
	GameEvents.fade_out_requested.emit()

func _on_start_requested(day: int) -> void:
	if _scene_transition_pending or _transition_active:
		return
	if day != 0 and (not SaveManager.day_selection_unlocked or day < 1 or day > SaveManager.LAST_DAY):
		return
	GameEvents.play_started.emit(day)
	change_scene(HOME_SCENE_PATH)

func _play_ending() -> void:
	if _scene_transition_pending:
		call_deferred("_finish_ending")
		return
	_scene_transition_pending = true
	GameEvents.fade_in_requested.emit()
	await GameEvents.fade_in_finished
	GameEvents.ending_started.emit()
	ending_screen.show()
	ending_video.loop = false
	ending_video.bus = AudioManager.MUSIC_BUS
	if ending_video.stream != null:
		var texture := ending_video.get_video_texture()
		if texture != null and texture.get_width() > 0 and texture.get_height() > 0:
			(ending_video.get_parent() as AspectRatioContainer).ratio = float(texture.get_width()) / texture.get_height()
			ending_video.play()
		else:
			push_warning("The ending video could not be loaded")
	GameEvents.fade_out_requested.emit()
	if ending_video.is_playing():
		await ending_video.finished
	if _transition_active:
		await GameEvents.fade_out_finished
	_scene_transition_pending = false
	await _transition_to_main_menu(true)
	GameEvents.ending_finished.emit()

func _transition_to_main_menu(advance_day: bool) -> void:
	if _scene_transition_pending:
		return
	_scene_transition_pending = true
	if advance_day:
		GameEvents.day_advance_requested.emit()
	GameEvents.menu_transition_started.emit()
	GameEvents.fade_in_requested.emit()
	await GameEvents.fade_in_finished
	await get_tree().create_timer(AudioManager.TRANSITION_SILENCE_SECONDS).timeout
	if ending_screen.visible:
		ending_screen.hide()
		ending_video.stop()
	GameEvents.diary_reset_requested.emit()
	_clear_world()
	var state := get_tree().get_first_node_in_group("state_manager")
	GameEvents.menu_shown.emit(state.current_day, state.game_completed)
	GameEvents.menu_entered.emit(AudioManager.FADE_SECONDS)
	GameEvents.fade_out_requested.emit()
	await GameEvents.fade_out_finished
	_scene_transition_pending = false

func change_scene(scene_path: String) -> void:
	if _scene_transition_pending:
		return
	var packed_scene := load(scene_path) as PackedScene
	if packed_scene == null:
		push_error("Unable to load scene: %s" % scene_path)
		return

	_scene_transition_pending = true
	var keep_music := scene_path == AudioManager.BUS_SCENE and world.get_child_count() > 0 and world.get_child(0) is BusStop
	GameEvents.scene_exiting.emit(scene_path, keep_music)
	GameEvents.fade_in_requested.emit()
	await GameEvents.fade_in_finished
	if not keep_music:
		await get_tree().create_timer(AudioManager.TRANSITION_SILENCE_SECONDS).timeout
	GameEvents.menu_hidden.emit()
	_clear_world()
	world.add_child(packed_scene.instantiate())
	GameEvents.scene_entered.emit(scene_path, keep_music)
	GameEvents.fade_out_requested.emit()
	await GameEvents.fade_out_finished
	_scene_transition_pending = false

func _clear_world() -> void:
	for child in world.get_children():
		child.free()

func _on_transition_changed(active: bool) -> void:
	_transition_active = active

func _finish_ending() -> void:
	GameEvents.ending_finished.emit()
