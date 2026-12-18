class_name MainNPC extends Sprite3D

# Variables
const CHARACTER_TEXTURE_PATH := "res://assets/characters/main_characters/character_%d.png"


func _ready() -> void:
	var state_manager := get_tree().get_first_node_in_group("state_manager")
	if state_manager == null:
		push_warning("StateManager group is missing; MainNPC is using its default texture")
		return
	var day := clampi(state_manager.current_day, 1, 7)
	var texture_path := CHARACTER_TEXTURE_PATH % day
	if ResourceLoader.exists(texture_path):
		var character_texture := load(texture_path) as Texture2D
		if character_texture == null:
			push_warning("MainNPC texture for day %d could not be loaded: %s" % [day, texture_path])
		else:
			texture = character_texture
			var npc_material := material_override as StandardMaterial3D
			if npc_material != null:
				npc_material.albedo_texture = character_texture
	else:
		push_warning("MainNPC texture for day %d was not found: %s" % [day, texture_path])
	_apply_day_scale(day)


func _apply_day_scale(day: int) -> void:
	var target_scale := 0.75 if day == 2 else 1.0
	var sprite_height := texture.get_height() * pixel_size if texture != null else 0.0
	var anchor_factor := 0.5 if centered else 1.0
	position.y -= sprite_height * (1.0 - target_scale) * anchor_factor
	scale = Vector3.ONE * target_scale
