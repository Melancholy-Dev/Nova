class_name Home extends Node3D

# Nodes
@export var directional_light: DirectionalLight3D
@export var player: Player


func _ready() -> void:
	var state_manager := get_tree().get_first_node_in_group("state_manager")
	if state_manager == null:
		return
	directional_light.light_energy = 0.0 if state_manager.is_evening else 0.5
	if state_manager.is_evening:
		player.global_position = Vector3(10.0, 1.95, -4.5)
		player.velocity = Vector3.ZERO
		player.reset_physics_interpolation()
