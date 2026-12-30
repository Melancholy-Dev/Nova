extends Node # Singleton autoload

# Signasls
signal layout_changed

# Variables
enum Layout { KEYBOARD, PLAYSTATION, XBOX, NINTENDO, GAMEPAD }
const AXIS_THRESHOLD := 0.65
var layout := Layout.KEYBOARD
var _device := -1


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.joy_connection_changed.connect(_on_joy_connection_changed)

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		_use_controller(event.device)
	elif event is InputEventJoypadMotion and absf(event.axis_value) >= AXIS_THRESHOLD:
		_use_controller(event.device)
	elif (
		(event is InputEventKey and event.pressed and not event.echo)
		or (event is InputEventMouseButton and event.pressed)
		or (event is InputEventMouseMotion and event.relative.length_squared() > 4.0)
	):
		_device = -1
		_set_layout(Layout.KEYBOARD)

func _use_controller(device: int) -> void:
	if device == _device:
		return
	_device = device
	var info := Input.get_joy_info(device)
	var controller_name := Input.get_joy_name(device) + " " + str(info.get("raw_name", ""))
	_set_layout(controller_layout(controller_name, int(info.get("vendor_id", 0))))

func _set_layout(value: Layout) -> void:
	if layout != value:
		layout = value
		layout_changed.emit()

func _on_joy_connection_changed(device: int, connected: bool) -> void:
	if not connected and device == _device:
		_device = -1
		_set_layout(Layout.KEYBOARD)

static func controller_layout(controller_name: String, vendor_id: int) -> Layout:
	if vendor_id == 0x054c:
		return Layout.PLAYSTATION
	if vendor_id == 0x057e:
		return Layout.NINTENDO
	if vendor_id == 0x045e:
		return Layout.XBOX
	var normalized_name := controller_name.to_lower()
	if "playstation" in normalized_name or "sony" in normalized_name or "dualshock" in normalized_name or "dualsense" in normalized_name or "ps3" in normalized_name or "ps4" in normalized_name or "ps5" in normalized_name:
		return Layout.PLAYSTATION
	if "nintendo" in normalized_name or "switch" in normalized_name or "joy-con" in normalized_name or "joycon" in normalized_name:
		return Layout.NINTENDO
	if "xbox" in normalized_name or "xinput" in normalized_name:
		return Layout.XBOX
	return Layout.GAMEPAD
