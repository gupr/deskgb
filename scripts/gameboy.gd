extends Node3D

@export var sensitivity: float = 0.001
@export var damping: float = 3.0
@export var grab_damping: float = 10.0
@export var max_speed: float = 0.6

@export var min_pitch_deg: float = -90.0
@export var max_pitch_deg: float = 90.0

@onready var lcd: MeshInstance3D = $GAMEBOY/STICKER/LCD
@onready var power_button = $GAMEBOY/POWER/StaticBody3D

var lcd_mat: StandardMaterial3D

var active : bool = false
var input_enabled := true

var is_grabbing: bool = false
var angular_velocity: Vector2 = Vector2.ZERO
var resetting: bool = false

var pitch: float = 0.0
var yaw: float = 0.0

func _ready():
	lcd_mat = lcd.get_active_material(0)

func _input(event):
	if not input_enabled:
		return
		
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_MIDDLE:
		is_grabbing = event.pressed

	if event is InputEventMouseMotion and is_grabbing:
		angular_velocity += event.relative * sensitivity
		angular_velocity = angular_velocity.limit_length(max_speed)
		resetting = false

	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		_reset_rotation()

func _process(delta):
	yaw += angular_velocity.x * delta * 60
	pitch += angular_velocity.y * delta * 60

	pitch = clamp(pitch, deg_to_rad(min_pitch_deg), deg_to_rad(max_pitch_deg))

	var yaw_basis = Basis(Vector3.UP, yaw)
	var pitch_basis = Basis(Vector3.RIGHT, pitch)

	transform.basis = yaw_basis * pitch_basis

	if is_grabbing:
		angular_velocity = angular_velocity.lerp(Vector2.ZERO, grab_damping * delta)
	else:
		angular_velocity = angular_velocity.lerp(Vector2.ZERO, damping * delta)

	if resetting:
		pitch = lerp(pitch, 0.0, delta * 5.0)
		yaw = lerp(yaw, 0.0, delta * 5.0)

		if abs(pitch) < 0.001 and abs(yaw) < 0.001:
			pitch = 0.0
			yaw = 0.0
			angular_velocity = Vector2.ZERO
			resetting = false

func _reset_rotation():
	resetting = true
	angular_velocity = Vector2.ZERO

func set_screen_texture(texture):
	if lcd_mat:
		lcd_mat.albedo_texture = texture
		lcd_mat.emission_texture = texture
		
func stream_audio(data):
	$Speaker.get_stream_playback().push_buffer(data)
	
func toggle_screen_overlay(on):
	if on:
		%SCREEN.visible = true
	else:
		%SCREEN.visible = false

func set_power(is_on: bool):
	if power_button:
		power_button.set_state(is_on)

	if is_on == active:
		return

	active = is_on

	if is_on:
		$PowerLight.light_energy = 1
		$GodotBoy.set_power(true)
	else:
		$PowerLight.light_energy = 0
		$GodotBoy.set_power(false)

func _on_static_body_3d_power_changed(is_on):
	set_power(is_on)
		
func get_active() -> bool:
	return active

func toggle_parallax(toggle : bool):
	lcd_mat.heightmap_enabled = toggle

func set_parallax_depth(value):
	lcd_mat.heightmap_scale = value
