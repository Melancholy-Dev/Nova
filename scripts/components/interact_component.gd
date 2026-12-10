class_name InteractComponent extends Node

# Nodes
@export var interaction_ray: RayCast3D

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and not event.is_echo():
		var animation_manager := get_tree().get_first_node_in_group("animation_manager")
		if animation_manager != null and animation_manager.transition_active:
			return
		if not interaction_ray.is_colliding():
			return
		var target = interaction_ray.get_collider()
		if target and target.has_method("interact"):
			target.interact()
