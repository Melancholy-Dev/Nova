class_name SceneManager extends Node

# Nodes
@export var main_menu: MainMenu
@export var world: Node3D
@export var animation_manager: AnimationManager
@export var ending_screen: ColorRect
@export var ending_video: VideoStreamPlayer

# Variables
var _scene_transition_pending := false
const HOME_SCENE_PATH := "res://scenes/environments/home.tscn"


func _ready() -> void:
	main_menu.start_requested.connect(_on_start_requested)

func _on_start_requested() -> void:
	if _scene_transition_pending:
		return
	var state_manager := get_tree().get_first_node_in_group("state_manager")
	if state_manager != null:
		state_manager.begin_play()
	await change_scene(HOME_SCENE_PATH)

func return_to_main_menu() -> void:
	await _transition_to_main_menu(true)

func abandon_to_main_menu() -> void:
	await _transition_to_main_menu(false)

func play_ending(diary: Control) -> void:
	if _scene_transition_pending:
		return
	_scene_transition_pending = true
	animation_manager.fade_in_start()
	await animation_manager.fade_in_finished
	diary.hide()
	ending_screen.show()
	ending_video.loop = false
	if ending_video.stream != null:
		var texture := ending_video.get_video_texture()
		if texture != null and texture.get_width() > 0 and texture.get_height() > 0:
			(ending_video.get_parent() as AspectRatioContainer).ratio = float(texture.get_width()) / texture.get_height()
			ending_video.play()
		else:
			push_warning("The ending video could not be loaded")
	animation_manager.fade_out_start()
	if ending_video.is_playing():
		await ending_video.finished
	if animation_manager.transition_active:
		await animation_manager.fade_out_finished
	_scene_transition_pending = false
	await return_to_main_menu()

func _transition_to_main_menu(advance_day: bool) -> void:
	if _scene_transition_pending:
		return
	var state_manager := get_tree().get_first_node_in_group("state_manager")
	if state_manager == null:
		push_warning("StateManager group is missing")
		return
	_scene_transition_pending = true
	if advance_day:
		state_manager.advance_day()
	animation_manager.fade_in_start()
	await animation_manager.fade_in_finished
	if ending_screen.visible:
		ending_screen.hide()
		ending_video.stop()
	for child in world.get_children():
		world.remove_child(child)
		child.queue_free()
	var audio_manager := get_tree().get_first_node_in_group("audio_manager")
	if audio_manager != null:
		audio_manager.stop_ambience()
	main_menu.refresh_for_day(state_manager.current_day, state_manager.game_completed)
	main_menu.visible = true
	main_menu.start_button.grab_focus()
	animation_manager.fade_out_start()
	await animation_manager.fade_out_finished
	_scene_transition_pending = false

func change_scene(scene_path: String) -> void:
	if _scene_transition_pending:
		return
	var packed_scene := load(scene_path) as PackedScene
	if packed_scene == null:
		push_error("Unable to load scene: %s" % scene_path)
		return

	_scene_transition_pending = true
	animation_manager.fade_in_start()
	await animation_manager.fade_in_finished
	main_menu.visible = false
	for child in world.get_children():
		world.remove_child(child)
		child.queue_free()
	var scene := packed_scene.instantiate()
	var state_manager := get_tree().get_first_node_in_group("state_manager")
	if state_manager != null and state_manager.is_final_day():
		_clear_weather(scene)
	world.add_child(scene)
	var audio_manager := get_tree().get_first_node_in_group("audio_manager")
	if audio_manager != null:
		audio_manager.play_scene_ambience(scene_path)
	animation_manager.fade_out_start()
	await animation_manager.fade_out_finished
	_scene_transition_pending = false

func _clear_weather(scene: Node) -> void:
	var environment := scene.get_node_or_null("Environment")
	if environment == null:
		return
	var world_environment := environment.get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_environment != null and world_environment.environment != null:
		var clear_environment := world_environment.environment.duplicate() as Environment
		clear_environment.volumetric_fog_enabled = false
		clear_environment.fog_enabled = false
		world_environment.environment = clear_environment
	for particle: GPUParticles3D in environment.find_children("*", "GPUParticles3D", true, false):
		particle.emitting = false
		particle.visible = false
