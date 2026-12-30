class_name Player extends CharacterBody3D

# Files
const PLAYER_1_TEXTURE := preload("res://assets/characters/player/player.png")
const PLAYER_1_BACK_TEXTURE := preload("res://assets/characters/player/player_back.png")
const PLAYER_2_TEXTURE := preload("res://assets/characters/player/player_2.png")
const PLAYER_2_BACK_TEXTURE := preload("res://assets/characters/player/player_2_back.png")

# Nodes
@onready var player_sprite: AnimatedSprite3D = $AnimatedSprite3D
@onready var interaction_ray: RayCast3D = $RayCast3D

# Variables
const SPEED := 5.0
const FOOTSTEP_INTERVAL := 0.4
var _is_outfit_2 := false
var _showing_back := false
var _transition_active := false
var _diary_open := false
var _conversation_locked := false
var _active_dialogues := 0
var _footstep_elapsed := 0.0
var _was_walking := false


func _ready() -> void:
	var state := get_tree().get_first_node_in_group("state_manager")
	_is_outfit_2 = state != null and state.has_changed_clothes
	GameEvents.player_position_requested.connect(_on_position_requested)
	GameEvents.outfit_changed.connect(_on_outfit_changed)
	GameEvents.transition_changed.connect(_on_transition_changed)
	GameEvents.diary_visibility_changed.connect(_on_diary_visibility_changed)
	GameEvents.conversation_staged.connect(_on_conversation_staged)
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	_apply_sprite_texture()

func _physics_process(delta: float) -> void:
	if _conversation_locked or _diary_open:
		return
	if not is_on_floor():
		velocity += get_gravity() * delta
	if _transition_active or _active_dialogues > 0:
		velocity.x = 0.0
		velocity.z = 0.0
		_footstep_elapsed = 0.0
		_was_walking = false
		move_and_slide()
		_update_sprite_facing()
		return

	var input_dir := _snap_direction(Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down"))
	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		interaction_ray.rotation.y = atan2(-input_dir.x, -input_dir.y)
		player_sprite.rotation.y = interaction_ray.rotation.y + PI
		velocity.x = direction.x * SPEED
		velocity.z = direction.z * SPEED
	else:
		velocity.x = 0.0
		velocity.z = 0.0
	move_and_slide()

	var walking := direction != Vector3.ZERO and get_real_velocity().length_squared() > 0.0001 and is_on_floor()
	if walking:
		_footstep_elapsed += delta
		if not _was_walking or _footstep_elapsed >= FOOTSTEP_INTERVAL:
			GameEvents.footstep.emit()
			_footstep_elapsed = 0.0
	else:
		_footstep_elapsed = 0.0
	_was_walking = walking
	_update_sprite_facing()

static func _snap_direction(direction: Vector2) -> Vector2:
	if direction.is_zero_approx():
		return Vector2.ZERO
	return Vector2.from_angle(snappedf(direction.angle(), TAU / 8.0))

func _update_sprite_facing() -> void:
	var camera := get_viewport().get_camera_3d()
	if camera == null:
		return
	var to_camera := camera.global_position - player_sprite.global_position
	var showing_back := player_sprite.global_transform.basis.z.dot(to_camera) < 0.0
	if showing_back != _showing_back:
		_showing_back = showing_back
		_apply_sprite_texture()

func _apply_sprite_texture() -> void:
	var texture: Texture2D
	if _is_outfit_2:
		texture = PLAYER_2_BACK_TEXTURE if _showing_back else PLAYER_2_TEXTURE
	else:
		texture = PLAYER_1_BACK_TEXTURE if _showing_back else PLAYER_1_TEXTURE
	player_sprite.sprite_frames.set_frame(player_sprite.animation, player_sprite.frame, texture)
	var material := player_sprite.material_override as StandardMaterial3D
	if material != null:
		material.albedo_texture = texture

func _on_outfit_changed(changed: bool) -> void:
	_is_outfit_2 = changed
	_apply_sprite_texture()

func _on_transition_changed(active: bool) -> void:
	_transition_active = active

func _on_diary_visibility_changed(open: bool) -> void:
	_diary_open = open
	velocity = Vector3.ZERO

func _on_position_requested(target_position: Vector3) -> void:
	global_position = target_position
	velocity = Vector3.ZERO
	reset_physics_interpolation()

func _on_conversation_staged(target_position: Vector3) -> void:
	_conversation_locked = true
	_on_position_requested(target_position)
	player_sprite.rotation.y = PI

func _on_dialogue_started(_resource: DialogueResource) -> void:
	_active_dialogues += 1

func _on_dialogue_ended(_resource: DialogueResource) -> void:
	_active_dialogues = maxi(0, _active_dialogues - 1)
