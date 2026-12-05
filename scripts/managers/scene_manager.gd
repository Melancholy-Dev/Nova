class_name SceneManager extends Node

# Nodes
@export var main_menu: MainMenu
@export var world: Node3D
@export var animation_manager: AnimationManager

# Variables
var _start_transition_pending := false
const HOME_SCENE_PATH := "res://scenes/environments/home.tscn"


func _ready() -> void:
	main_menu.start_requested.connect(_on_start_requested)
	animation_manager.fade_in_finished.connect(_on_fade_in_finished)

func _on_start_requested() -> void:
	if _start_transition_pending:
		return
	_start_transition_pending = true
	animation_manager.fade_in_start()

func _on_fade_in_finished() -> void:
	if not _start_transition_pending:
		return
	_start_transition_pending = false

	var home_scene := load(HOME_SCENE_PATH) as PackedScene
	if home_scene == null:
		push_error("Unable to load the home scene: %s" % HOME_SCENE_PATH)
		animation_manager.fade_out_start()
		return
	var home := home_scene.instantiate()
	main_menu.visible = false
	home.ready.connect(_on_home_ready)
	world.add_child(home)

func _on_home_ready() -> void:
	animation_manager.fade_out_start()
