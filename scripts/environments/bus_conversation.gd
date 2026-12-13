class_name BusConversation extends Interactable

# Nodes
@export var player: Player
@export var main_npc: Sprite3D
@export var phantom_camera: PhantomCamera3D
@onready var animation_manager: AnimationManager = get_tree().get_first_node_in_group("animation_manager")

# Variables
const HOME_SCENE_PATH := "res://scenes/environments/home.tscn"


func begin_conversation() -> void:
	if not is_instance_valid(player) or not is_instance_valid(main_npc) or not is_instance_valid(phantom_camera) or animation_manager == null:
		push_warning("Bus conversation references are missing")
		return
	animation_manager.fade_in_start()
	await animation_manager.fade_in_finished
	player.set_physics_process(false)
	player.global_position = main_npc.global_position + Vector3(1.8, 0, 0)
	player.velocity = Vector3.ZERO
	var player_sprite := player.get_node("AnimatedSprite3D") as AnimatedSprite3D
	player_sprite.rotation.y = PI
	player.reset_physics_interpolation()
	#phantom_camera.follow_mode = PhantomCamera3D.FollowMode.NONE
	#phantom_camera.global_position = main_npc.global_position + Vector3(3.5, 3.8, -4.8)
	phantom_camera.follow_offset = Vector3(1.5, 1.75, -3.0) # Offset: 2, 1.75, -2.5
	var camera_rotation := phantom_camera.get_third_person_rotation_degrees()
	camera_rotation.y = 135.0
	phantom_camera.set_third_person_rotation_degrees(camera_rotation)
	animation_manager.fade_out_start()
	await animation_manager.fade_out_finished

func return_home() -> void:
	var scene_manager := get_tree().get_first_node_in_group("scene_manager")
	if scene_manager == null:
		push_warning("SceneManager group is missing")
		return
	scene_manager.change_scene(HOME_SCENE_PATH)
