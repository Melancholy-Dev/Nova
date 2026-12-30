@tool extends PhantomCamera3D


func _ready() -> void:
	super()
	if not Engine.is_editor_hint():
		GameEvents.conversation_staged.connect(_on_conversation_staged)

func _on_conversation_staged(_position: Vector3) -> void:
	follow_offset = Vector3(1.5, 1.75, -3.0)
	var camera_rotation := get_third_person_rotation_degrees()
	camera_rotation.y = 135.0
	set_third_person_rotation_degrees(camera_rotation)
