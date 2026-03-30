extends StaticBody3D
@onready var audio = get_parent().get_node("AudioStreamPlayer3D")

@export var press_sound : AudioStream
@export var release_sound : AudioStream
@export var button_id: String
@export var press_depth: float = 0.005
@export var press_speed: float = 15.0
@export var press_direction: Vector3 = Vector3(0, 0, -1)

var root: Node3D
var original_pos: Vector3
var pressed_pos: Vector3
var is_pressed := false

func _ready():
	root = get_parent()
	original_pos = root.position
	pressed_pos = original_pos + press_direction * press_depth

func _process(delta):
	pressed_pos = original_pos + press_direction * press_depth
	
	if is_pressed:
		root.position = root.position.lerp(pressed_pos, delta * press_speed)
	else:
		root.position = root.position.lerp(original_pos, delta * press_speed)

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
	Input.action_press(button_id)
	
	if audio:
		audio.stream = press_sound
		audio.pitch_scale = randf_range(0.95, 1.05) 
		audio.play()

func _release():
	if not is_pressed:
		return
	is_pressed = false
	Input.action_release(button_id)
	
	if audio:
		audio.stream = release_sound
		audio.pitch_scale = randf_range(0.95, 1.05)
		audio.play()
