class_name BusStop extends Node3D

# Nodes
@export var bus: Node3D

# Variables
var _active_dialogues := 0
const BUS_SCENE_PATH := "res://scenes/environments/bus.tscn"
const WAIT_SECONDS := 45.0
const ARRIVAL_SECONDS := 5.0
const BUS_STOP_POSITION := Vector3(3.5, 2.5, 4.5)


func _ready() -> void:
	DialogueManager.dialogue_started.connect(_on_dialogue_started)
	DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	_arrive_bus()

func _arrive_bus() -> void:
	await get_tree().create_timer(WAIT_SECONDS).timeout
	var tween := create_tween()
	tween.set_trans(Tween.TRANS_SINE)
	tween.set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(bus, "position", BUS_STOP_POSITION, ARRIVAL_SECONDS)
	await tween.finished
	while _active_dialogues > 0:
		await DialogueManager.dialogue_ended
	var scene_manager := get_tree().get_first_node_in_group("scene_manager")
	await scene_manager.change_scene(BUS_SCENE_PATH)

func _on_dialogue_started(_resource: DialogueResource) -> void:
	_active_dialogues += 1

func _on_dialogue_ended(_resource: DialogueResource) -> void:
	_active_dialogues = maxi(0, _active_dialogues - 1)
