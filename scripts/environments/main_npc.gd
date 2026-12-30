class_name MainNPC extends Sprite3D

# Files
const TEXTURES := [
	preload("res://assets/characters/main_characters/character_1.png"),
	preload("res://assets/characters/main_characters/character_2.png"),
	preload("res://assets/characters/main_characters/character_3.png"),
	preload("res://assets/characters/main_characters/character_4.png"),
	preload("res://assets/characters/main_characters/character_5.png"),
	preload("res://assets/characters/main_characters/character_6.png"),
]


func _ready() -> void:
	var state := get_tree().get_first_node_in_group("state_manager")
	if state == null:
		return
	var day := clampi(state.current_day, 1, TEXTURES.size())
	texture = TEXTURES[day - 1]
	var material := material_override as StandardMaterial3D
	if material != null:
		material.albedo_texture = texture
	if day == 2:
		var anchor_factor := 0.5 if centered else 1.0
		position.y -= texture.get_height() * pixel_size * 0.25 * anchor_factor
		scale = Vector3.ONE * 0.75
