class_name SceneManager extends Node

# Nodes
@export var main_menu: MainMenu
@export var world: Node3D
@export var animation_manager: AnimationManager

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
	world.add_child(packed_scene.instantiate())
	var audio_manager := get_tree().get_first_node_in_group("audio_manager")
	if audio_manager != null:
		audio_manager.play_scene_ambience(scene_path)
	animation_manager.fade_out_start()
	await animation_manager.fade_out_finished
	_scene_transition_pending = false
