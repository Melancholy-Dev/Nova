class_name MovementComponent extends Node

# Nodes
@export var p: Player
@export var interaction_ray: RayCast3D

# Variables
const SPEED = 5.0

func update(delta: float) -> void:
	# Gravity
	if not p.is_on_floor():
		p.velocity += p.get_gravity() * delta
	# Movement
	var input_dir := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction := (p.transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		interaction_ray.rotation.y = atan2(-input_dir.x, -input_dir.y)
		p.velocity.x = direction.x * SPEED
		p.velocity.z = direction.z * SPEED
	else:
		p.velocity.x = move_toward(p.velocity.x, 0, SPEED)
		p.velocity.z = move_toward(p.velocity.z, 0, SPEED)
	p.move_and_slide()
