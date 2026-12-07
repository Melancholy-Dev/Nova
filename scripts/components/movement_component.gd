class_name MovementComponent extends Node

# Nodes
@export var p: Player
@export var interaction_ray: RayCast3D
@export var player_sprite: AnimatedSprite3D
var animation_manager: AnimationManager

# Variables
const SPEED = 5.0
const FOOTSTEP_INTERVAL := 0.4
var _active_dialogues := 0
var _footstep_elapsed := 0.0
var _was_walking := false

func _ready() -> void:
	animation_manager = get_tree().get_first_node_in_group("animation_manager")
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)

func update(delta: float) -> void:
	# Gravity
	if not p.is_on_floor():
		p.velocity += p.get_gravity() * delta
	if _active_dialogues > 0 or (animation_manager != null and animation_manager.transition_active):
		p.velocity.x = 0
		p.velocity.z = 0
		_footstep_elapsed = 0.0
		_was_walking = false
		p.move_and_slide()
		return
	# Movement
	var input_dir := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := (p.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		interaction_ray.rotation.y = atan2(-input_dir.x, -input_dir.y)
		player_sprite.rotation.y = interaction_ray.rotation.y + PI
		p.velocity.x = direction.x * SPEED
		p.velocity.z = direction.z * SPEED
	else:
		p.velocity.x = move_toward(p.velocity.x, 0, SPEED)
		p.velocity.z = move_toward(p.velocity.z, 0, SPEED)
	var previous_position := p.global_position
	p.move_and_slide()
	var displacement := p.global_position - previous_position
	if direction and Vector2(displacement.x, displacement.z).length() > 0.01 and p.is_on_floor():
		if not _was_walking:
			_play_footstep()
			_was_walking = true
			_footstep_elapsed = 0.0
		else:
			_footstep_elapsed += delta
			if _footstep_elapsed >= FOOTSTEP_INTERVAL:
				_play_footstep()
				_footstep_elapsed = 0.0
	else:
		_was_walking = false
		_footstep_elapsed = 0.0

func _play_footstep() -> void:
	var audio_manager := get_tree().get_first_node_in_group("audio_manager")
	if audio_manager != null:
		audio_manager.play_footstep()

func _on_dialogue_started(_resource: DialogueResource) -> void:
	_active_dialogues += 1

func _on_dialogue_ended(_resource: DialogueResource) -> void:
	_active_dialogues = maxi(0, _active_dialogues - 1)
