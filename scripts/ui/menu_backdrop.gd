class_name MenuBackdrop extends Node3D

# Files
const HAPPY_TEXTURES := [
	preload("res://assets/characters/happy/player_happy.png"),
	preload("res://assets/characters/happy/character_1_happy.png"),
	preload("res://assets/characters/happy/character_2_happy.png"),
	preload("res://assets/characters/happy/character_3_happy.png"),
	preload("res://assets/characters/happy/character_4_happy.png"),
	preload("res://assets/characters/happy/character_5_happy.png"),
	preload("res://assets/characters/happy/character_6_happy.png"),
]

# Variables
@onready var _characters := $Characters.get_children()
@onready var _weather := $Environment/WorldEnvironment
@onready var _rainy_environment: Environment = _weather.environment
var _normal_textures: Array[Texture2D] = []


func _enter_tree() -> void:
	$Player.free()
	$Camera/Camera3D/PhantomCameraHost.free()
	$Camera/PhantomCamera3D.free()

func _ready() -> void:
	GameEvents.menu_backdrop_changed.connect(refresh_for_day)
	for character in _characters:
		_normal_textures.append(character.texture)

func refresh_for_day(day: int, completed: bool) -> void:
	for i in range(_characters.size()):
		var character: Sprite3D = _characters[i]
		var texture: Texture2D = HAPPY_TEXTURES[i] if completed else _normal_textures[i]
		character.visible = i == 0 or completed or i < day
		character.texture = texture
		(character.material_override as StandardMaterial3D).albedo_texture = texture
	for particle: GPUParticles3D in $Environment.find_children("*", "GPUParticles3D", true, false):
		particle.emitting = not completed
		particle.visible = not completed
	if completed:
		var clear := _rainy_environment.duplicate()
		clear.volumetric_fog_enabled = false
		clear.fog_enabled = false
		_weather.environment = clear
	else:
		_weather.environment = _rainy_environment
