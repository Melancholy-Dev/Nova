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

# Variables
var _active_dialogues := 0
const BUS_SCENE_PATH := "res://scenes/environments/bus.tscn"
const WAIT_SECONDS := 45.0
const ARRIVAL_SECONDS := 5.0
const BUS_SOUND_DELAY_SECONDS := 38.0
const BUS_STOP_POSITION := Vector3(3.5, 2.5, 4.5)


func _ready() -> void:
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	city_ambience.bus = "Ambient"
	bus_arrival_sound.bus = "Sound Effects"
	city_ambience.stream = CITY_AMBIENCES.pick_random() as AudioStreamWAV
	city_ambience.play()
	_arrive_bus()

func _arrive_bus() -> void:
	await get_tree().create_timer(BUS_SOUND_DELAY_SECONDS).timeout
	bus_arrival_sound.play()
	var movement_delay := maxf(WAIT_SECONDS - BUS_SOUND_DELAY_SECONDS, 0.0)
	if movement_delay > 0.0:
		await get_tree().create_timer(movement_delay).timeout
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(bus, "position", BUS_STOP_POSITION, ARRIVAL_SECONDS)
	await tween.finished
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
