class_name Home extends Node3D

# Nodes
@export var directional_light: DirectionalLight3D


func _ready() -> void:
	var state_manager := get_tree().get_first_node_in_group("state_manager")
	if state_manager == null:
		return
	directional_light.light_energy = 0.0 if state_manager.is_evening else 0.5
	if state_manager.is_final_day():
		$Environment/Rain.emitting = false
		$Environment/Rain.hide()
		$Environment/InteriorFogExclusion.hide()
		var clear := $Environment/WorldEnvironment.environment.duplicate() as Environment
		clear.volumetric_fog_enabled = false
		clear.fog_enabled = false
		$Environment/WorldEnvironment.environment = clear
	if state_manager.is_evening:
		GameEvents.player_position_requested.emit(Vector3(10.0, 1.95, -4.5))
