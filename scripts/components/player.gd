class_name Player extends CharacterBody3D

# Nodes
@export var mc: MovementComponent

func _physics_process(delta: float) -> void:
	mc.update(delta)
