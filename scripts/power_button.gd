extends StaticBody3D

signal power_changed(is_on)
@onready var audio = get_parent().get_node("AudioStreamPlayer3D")

@export var axis: Vector3 = Vector3.RIGHT
@export var length: float = 0.03
@export var snap_speed: float = 10.0
@export var drag_sensitivity: float = 0.002

@export var slider_root: Node3D

var dragging := false
var t := 0.0
var target_t := 0.0

var start_pos: Vector3

func _ready():
	if slider_root == null:
		slider_root = get_parent()

	start_pos = slider_root.transform.origin
	axis = axis.normalized()

func _input_event(camera, event, position, normal, shape_idx):
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		dragging = event.pressed

func _input(event):
	if dragging and event is InputEventMouseMotion:
		var delta = event.relative.x * drag_sensitivity
		t = clamp(t + delta, 0.0, 1.0)

	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		if dragging:
			dragging = false
			_snap()

func _snap():
	if t > 0.5:
		target_t = 1.0
		emit_signal("power_changed", true)
	else:
		target_t = 0.0
		emit_signal("power_changed", false)

func set_state(is_on: bool):
	if dragging:
		return
	target_t = 1.0 if is_on else 0.0
	audio.pitch_scale = randf_range(0.95, 1.05)
	audio.play()

func _process(delta):
	if not dragging:
		t = lerp(t, target_t, delta * snap_speed)

	slider_root.transform.origin = start_pos + axis * (t * length)
