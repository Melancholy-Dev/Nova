class_name BusStop extends Node3D

# Files
const CITY_AMBIENCES: Array[AudioStreamWAV] = [
	preload("res://assets/audio/sounds/ambience/city/ambience_city_1.wav"),
	preload("res://assets/audio/sounds/ambience/city/ambience_city_2.wav"),
	preload("res://assets/audio/sounds/ambience/city/ambience_city_3.wav"),
	preload("res://assets/audio/sounds/ambience/city/ambience_city_4.wav"),
	preload("res://assets/audio/sounds/ambience/city/ambience_city_5.wav"),
	preload("res://assets/audio/sounds/ambience/city/ambience_city_6.wav"),
]

# Nodes
@export var bus: Node3D
@export var city_ambience: AudioStreamPlayer
@export var bus_arrival_sound: AudioStreamPlayer
@onready var bus_animation_player := bus.get_node("AnimationPlayer")

# Variables
var _active_dialogues := 0
var _city_fade: Tween
var _leaving := false
const BUS_SCENE_PATH := "res://scenes/environments/bus.tscn"
const WAIT_SECONDS := 45.0
const BUS_SOUND_DELAY_SECONDS := 38.0


func _ready() -> void:
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	city_ambience.bus = "Ambient"
	bus_arrival_sound.bus = "Sound Effects"
	city_ambience.stream = CITY_AMBIENCES.pick_random() as AudioStreamWAV
	var volume := city_ambience.volume_db
	city_ambience.volume_db = -80.0
	city_ambience.play()
	fade_city_ambience(volume)
	_arrive_bus()

func fade_city_ambience(volume: float) -> void:
	if _city_fade != null:
		_city_fade.kill()
	_city_fade = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_city_fade.tween_property(city_ambience, "volume_db", volume, AudioManager.FADE_SECONDS)

func prepare_exit() -> void:
	_leaving = true
	bus_arrival_sound.stop()
	fade_city_ambience(AudioManager.SILENT_DB)

func _arrive_bus() -> void:
	await get_tree().create_timer(BUS_SOUND_DELAY_SECONDS, false).timeout
	if _leaving:
		return
	bus_arrival_sound.play()
	var movement_delay := maxf(WAIT_SECONDS - BUS_SOUND_DELAY_SECONDS, 0.0)
	if movement_delay > 0.0:
		await get_tree().create_timer(movement_delay, false).timeout
	if _leaving:
		return
	bus_animation_player.play(&"bus_arriving")
	await bus_animation_player.animation_finished
	if _leaving:
		return
	if bus_arrival_sound.playing:
		await bus_arrival_sound.finished
	while _active_dialogues > 0:
		await DialogueManager.dialogue_ended
	var scene_manager := get_tree().get_first_node_in_group("scene_manager")
	await scene_manager.change_scene(BUS_SCENE_PATH)

func _on_dialogue_started(_resource: DialogueResource) -> void:
	_active_dialogues += 1

func _on_dialogue_ended(_resource: DialogueResource) -> void:
	_active_dialogues = maxi(0, _active_dialogues - 1)
