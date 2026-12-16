extends Node3D

## Adds a subtle visual sway to the bus and its player sprite without moving collisions.

const VERTICAL_AMPLITUDE := 0.015
const SIDE_AMPLITUDE := 0.006
const ROLL_AMPLITUDE := 0.0015
const PITCH_AMPLITUDE := 0.0007

var _elapsed := 0.0
var _visual_nodes: Array[VisualInstance3D] = []
var _base_transforms: Array[Transform3D] = []
var _player_body: Node3D
var _player_sprite: AnimatedSprite3D
var _player_sprite_base_transform := Transform3D.IDENTITY
var _player_sprite_base_rotation := Vector3.ZERO


func _ready() -> void:
	for node in find_children("*", "VisualInstance3D", true, false):
		var visual := node as VisualInstance3D
		# Keep the CSG collision fixed and animate a render-only copy instead.
		if visual is CSGShape3D and (visual as CSGShape3D).use_collision:
			var collider_visual := visual as CSGShape3D
			var render_copy := collider_visual.duplicate() as CSGShape3D
			render_copy.name = "%sVisual" % collider_visual.name
			render_copy.use_collision = false
			collider_visual.visible = false
			collider_visual.get_parent().add_child(render_copy)
			visual = render_copy

		_visual_nodes.append(visual)
		_base_transforms.append(global_transform.affine_inverse() * visual.global_transform)

	# Select this bus scene's player when multiple player_sprite nodes exist.
	var player_candidate := get_node_or_null("../../Player") as Node3D
	for node in get_tree().get_nodes_in_group(&"player_sprite"):
		var sprite := node as AnimatedSprite3D
		if sprite != null and sprite.get_parent() == player_candidate:
			_player_sprite = sprite
			_player_body = player_candidate
			_player_sprite_base_transform = (
				_player_body.global_transform.affine_inverse()
				* _player_sprite.global_transform
			)
			_player_sprite_base_rotation = _player_sprite.rotation
			break


func _process(delta: float) -> void:
	_elapsed += delta
	var vertical_offset := sin(_elapsed * TAU * 1.1) * VERTICAL_AMPLITUDE
	var side_offset := sin(_elapsed * TAU * 0.72 + 0.8) * SIDE_AMPLITUDE
	var roll := sin(_elapsed * TAU * 0.55 + 0.4) * ROLL_AMPLITUDE
	var pitch := sin(_elapsed * TAU * 0.83 + 1.1) * PITCH_AMPLITUDE
	var motion := Transform3D(
		Basis.from_euler(Vector3(roll, 0.0, pitch)),
		Vector3(0.0, vertical_offset, side_offset)
	)

	for index in _visual_nodes.size():
		var visual := _visual_nodes[index]
		if is_instance_valid(visual):
			visual.global_transform = global_transform * motion * _base_transforms[index]

	if is_instance_valid(_player_body) and is_instance_valid(_player_sprite):
		var player_base_transform := _player_body.global_transform * _player_sprite_base_transform
		var bus_motion_in_world := global_transform * motion * global_transform.affine_inverse()
		var sway_offset_world := (bus_motion_in_world * player_base_transform).origin - player_base_transform.origin
		var sway_offset_local := _player_body.global_transform.basis.inverse() * sway_offset_world
		_player_sprite.position = _player_sprite_base_transform.origin + sway_offset_local

		var player_basis := _player_body.global_transform.basis
		var local_sway_rotation := player_basis.inverse() * bus_motion_in_world.basis * player_basis
		var local_sway_euler := local_sway_rotation.get_euler()
		var player_rotation := _player_sprite.rotation
		_player_sprite.rotation = Vector3(
			_player_sprite_base_rotation.x + local_sway_euler.x,
			player_rotation.y,
			_player_sprite_base_rotation.z + local_sway_euler.z
		)
