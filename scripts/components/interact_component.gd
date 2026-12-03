class_name InteractComponent extends Node

# Nodes
@export var interaction_ray: RayCast3D

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not event.is_echo():
		if not interaction_ray.is_colliding():
			return

		var target = interaction_ray.get_collider()
		if target and target.has_method("interact"):
			target.interact()
