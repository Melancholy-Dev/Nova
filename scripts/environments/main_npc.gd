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
	if not ResourceLoader.exists(texture_path):
		push_warning("MainNPC texture for day %d was not found: %s" % [day, texture_path])
		return
	var character_texture := load(texture_path) as Texture2D
	if character_texture == null:
		push_warning("MainNPC texture for day %d could not be loaded: %s" % [day, texture_path])
		return
	texture = character_texture
	var npc_material := material_override as StandardMaterial3D
	if npc_material != null:
		npc_material.albedo_texture = character_texture
