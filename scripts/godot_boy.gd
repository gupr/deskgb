class_name GBController
extends Node

@export_dir var roms_dir: String = "res://roms"

@onready var gameboy = get_parent()

const controls = {
	"gb_a": JOY_BUTTON_A,
	"gb_b": JOY_BUTTON_B,
	"gb_start": JOY_BUTTON_START,
	"gb_select": JOY_BUTTON_BACK,
	"gb_up": JOY_BUTTON_DPAD_UP,
	"gb_down": JOY_BUTTON_DPAD_DOWN,
	"gb_left": JOY_BUTTON_DPAD_LEFT,
	"gb_right": JOY_BUTTON_DPAD_RIGHT,
}

var speed = 1.0
var ff : bool = false

var gb: GodotBoy = null
var save_path: String
var rom: Rom

var is_running := false
var ticks := 0.0

var current_rom_buffer: PackedByteArray = PackedByteArray()
var current_rom_name: String = ""

func _ready():
	get_window().files_dropped.connect(_on_files_dropped)

func _process(delta: float) -> void:
	if not is_running or gb == null:
		return

	var current_speed = speed if ff else 1.0
	current_speed = clamp(current_speed, 1.0, 8.0)

	ticks += (4194304.0 * delta * current_speed)

	for c in controls:
		if Input.is_action_just_pressed(c):
			gb.key_down(controls[c])
		if Input.is_action_just_released(c):
			gb.key_up(controls[c])

	ticks -= gb.cycle(ticks, true)

func set_power(on: bool) -> void:
	if on and not is_running:
		gameboy.set_power(true)
		_start_emulator()
	elif not on and is_running:
		gameboy.set_power(false)
		_stop_emulator()

func _start_emulator() -> void:
	is_running = true
	ticks = 0.0

	gb = GodotBoy.new()

	if current_rom_buffer.size() > 0:
		gb.load_rom_buffer(current_rom_buffer)
		save_path = "user://" + current_rom_name + ".save"
	else:
		var files = DirAccess.get_files_at(roms_dir)
		for f in files:
			if f.ends_with(".gb.import") or f.ends_with(".gbc.import"):
				f = f.trim_suffix(".import")
				rom = load(roms_dir.path_join(f))
				break

		if rom == null:
			push_error("No ROM found")
			return

		current_rom_buffer = rom.rom
		current_rom_name = rom.resource_path.get_file()

		gb.load_rom_buffer(current_rom_buffer)
		save_path = "user://" + current_rom_name + ".save"

	var ram_file = FileAccess.open(save_path, FileAccess.READ)
	if ram_file != null:
		gb.load_ram_buffer(ram_file.get_buffer(ram_file.get_length()))

	gb.screen_update.connect(func(texture):
		gameboy.set_screen_texture(texture)
	)

	gb.ram_update.connect(func(data):
		var f = FileAccess.open(save_path, FileAccess.WRITE)
		f.store_buffer(data)
	)

	gb.push_audio_buffer.connect(func(data):
		gameboy.stream_audio(data)
	)

# Drag & drop files support
func _on_files_dropped(files: PackedStringArray):
	print("FILES:", files)

	if files.is_empty():
		return

	var path = files[0]

	if not path.ends_with(".gb") and not path.ends_with(".gbc"):
		return

	var f = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return

	current_rom_buffer = f.get_buffer(f.get_length())
	current_rom_name = path.get_file()

	if not is_running:
		set_power(true)
	else:
		_load_current_rom()

func _load_current_rom():
	if current_rom_buffer.size() == 0:
		return

	gb.load_rom_buffer(current_rom_buffer)
	save_path = "user://" + current_rom_name + ".save"


func _stop_emulator() -> void:
	is_running = false
	gb = null
	ticks = 0.0

	gameboy.set_screen_texture(null)

func _on_pause_menu_pause() -> void:
	process_mode = PROCESS_MODE_DISABLED
	gameboy.input_enabled = false

func _on_pause_menu_restart() -> void:
	if is_running and current_rom_buffer.size() > 0:
		gb.load_rom_buffer(current_rom_buffer)

func _on_pause_menu_resume() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	gameboy.input_enabled = true
	
func _on_pause_menu_screen_toggled(on):
	gameboy.toggle_screen_overlay(on)

func _on_pause_menu_ff_toggled(value):
	ff = value

func _on_pause_menu_ff_set_speed(value):
	speed = value

func _on_pause_menu_parallax_depth(depth):
	gameboy.set_parallax_depth(depth)

func _on_pause_menu_parallax_toggled(toggled):
	gameboy.toggle_parallax(toggled)
