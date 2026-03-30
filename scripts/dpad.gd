extends StaticBody3D

@onready var audio = get_parent().get_node("AudioStreamPlayer3D")

@export var press_sound : AudioStream
@export var release_sound : AudioStream
@export var action_name: String

@export var press_angle := 0.2
@export var press_speed := 12.0
@export var axis: Vector3 = Vector3.RIGHT

var is_pressed := false
var current := 0.0
var target := 0.0

@export var dpad_root: Node3D
var base_basis: Basis

func _ready():
	if dpad_root == null:
		dpad_root = get_parent()
	base_basis = dpad_root.transform.basis
	axis = axis.normalized()

func _process(delta):
	if not is_pressed:
		return

	current = lerp(current, target, delta * press_speed)
	dpad_root.transform.basis = base_basis * Basis(axis, current)

func _input_event(camera, event, position, normal, shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_press()

func _input(event):
	if is_pressed and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_release()

func _press():
	if is_pressed:
		return

	is_pressed = true
	target = press_angle

	Input.action_press(action_name)

	if audio:
		audio.stream = press_sound
		audio.pitch_scale = randf_range(0.95, 1.05)
		audio.play()

func _release():
	if not is_pressed:
		return

	is_pressed = false
	target = 0.0

	Input.action_release(action_name)

	dpad_root.transform.basis = base_basis
	current = 0.0

	if audio:
		audio.stream = release_sound
		audio.pitch_scale = randf_range(0.95, 1.05)
		audio.play()
