extends Node3D

@onready var camera: Camera3D = $Camera3D
@onready var gameboy = $Gameboy

@export var scale_step: float = 0.1
@export var min_scale: float = 0.2
@export var max_scale: float = 3
@export var scale_smoothness: float = 7

var target_scale: float = 1.0
var scale_factor: float = 1.0
var base_window_size: Vector2i = Vector2i(1280, 960)

var anchor_center: Vector2i
var scaling := false

var dragging: bool = false
var drag_locked: bool = false
var last_mouse_pos: Vector2

func _ready():
	get_viewport().transparent_bg = true
	
	_update_passthrough()

	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_TRANSPARENT, true)
	DisplayServer.window_set_flag(DisplayServer.WINDOW_FLAG_BORDERLESS, true)

	_update_anchor()

func _process(delta):
	scale_factor = lerp(scale_factor, target_scale, delta * scale_smoothness)

	if abs(scale_factor - target_scale) < 0.001:
		scale_factor = target_scale
		scaling = false

	_apply_window_scale()

func _input(event):
	if not $Gameboy.input_enabled:
		return

	if event is InputEventMouseButton:

		if event.button_index == MOUSE_BUTTON_LEFT:

			if event.pressed:
				var hit = _get_raycast_hit(event.position)

				if hit:
					var node = hit.collider

					while node:
						if node.is_in_group("button"):
							drag_locked = true
							dragging = false
							return

						if node.is_in_group("gameboy"):
							_update_passthrough()

							dragging = true
							drag_locked = false
							last_mouse_pos = Vector2(DisplayServer.mouse_get_position())
							return

						node = node.get_parent()

			else:
				dragging = false
				drag_locked = false
				_update_anchor()
				_update_passthrough()

		elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
			if not scaling:
				_update_anchor()
				scaling = true

			target_scale = clamp(target_scale + scale_step, min_scale, max_scale)

		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if not scaling:
				_update_anchor()
				scaling = true

			target_scale = clamp(target_scale - scale_step, min_scale, max_scale)

	if event is InputEventMouseMotion and dragging and not drag_locked:
		var current_mouse: Vector2 = Vector2(DisplayServer.mouse_get_position())
		var delta = current_mouse - last_mouse_pos
		last_mouse_pos = current_mouse

		DisplayServer.window_set_position(
			DisplayServer.window_get_position() + Vector2i(delta)
		)

func _apply_window_scale():
	var new_size: Vector2i = Vector2i(base_window_size * scale_factor)
	var new_pos: Vector2i

	if dragging:
		new_pos = DisplayServer.window_get_position()
	else:
		new_pos = anchor_center - new_size / 2

	DisplayServer.window_set_size(new_size)
	DisplayServer.window_set_position(new_pos)
	
	_update_passthrough()

func _update_anchor():
	var pos = DisplayServer.window_get_position()
	var size = DisplayServer.window_get_size()
	anchor_center = pos + size / 2

func _get_raycast_hit(mouse_pos: Vector2):
	var from = camera.project_ray_origin(mouse_pos)
	var to = from + camera.project_ray_normal(mouse_pos) * 5000.0

	var space_state = get_world_3d().direct_space_state
	var query = PhysicsRayQueryParameters3D.create(from, to)

	return space_state.intersect_ray(query)
	
func _update_passthrough():
	var mesh = gameboy.get_node("GAMEBOY") as MeshInstance3D
	var aabb = mesh.get_aabb()

	var corners = [
		aabb.position,
		aabb.position + Vector3(aabb.size.x, 0, 0),
		aabb.position + Vector3(0, aabb.size.y, 0),
		aabb.position + Vector3(0, 0, aabb.size.z),
		aabb.position + Vector3(aabb.size.x, aabb.size.y, 0),
		aabb.position + Vector3(aabb.size.x, 0, aabb.size.z),
		aabb.position + Vector3(0, aabb.size.y, aabb.size.z),
		aabb.position + aabb.size
	]

	var points_2d: PackedVector2Array = []

	for c in corners:
		var global = mesh.global_transform * c
		var screen_pos = camera.unproject_position(global)
		points_2d.append(screen_pos)

	var hull = Geometry2D.convex_hull(points_2d)

	DisplayServer.window_set_mouse_passthrough(hull)
