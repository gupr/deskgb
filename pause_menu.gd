extends PanelContainer

signal pause
signal resume
signal restart
signal screen_toggled(on)
signal ff_toggled(on)
signal ff_set_speed(speed)
signal parallax_toggled(toggled)
signal parallax_depth(depth)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		toggle()


func toggle():
	visible = !visible
	if visible:
		pause.emit()
	else:
		resume.emit()


func _on_resume_pressed() -> void:
	toggle()


func _on_restart_pressed() -> void:
	toggle()
	restart.emit()

func qwer():
	pass


func _on_exit_pressed():
	get_tree().quit()



func _on_screen_toggle_toggled(toggled_on):
	screen_toggled.emit(toggled_on)

func _on_ff_toggle_toggled(toggled_on):
	ff_toggled.emit(toggled_on)
	
func _on_ff_slider_value_changed(value):
	ff_set_speed.emit(value)


func _on_para_toggle_toggled(toggled_on):
	parallax_toggled.emit(toggled_on)
	if (toggled_on):
		$MarginContainer/VBoxContainer/ParallaxContainer/ParaToggle.text = "Parallax = On"
	else:
		$MarginContainer/VBoxContainer/ParallaxContainer/ParaToggle.text = "Parallax = Off"

func _on_para_slider_value_changed(value):
	parallax_depth.emit(value)

func _on_always_top_toggled(toggled_on):
	get_window().always_on_top = toggled_on
	if (toggled_on):
		$MarginContainer/VBoxContainer/AlwaysTop.text = "Window Always on Top = True"
	else:
		$MarginContainer/VBoxContainer/AlwaysTop.text = "Window Always on Top = False"


func _on_v_sync_toggled(toggled_on):
	if (toggled_on):	
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
		$MarginContainer/VBoxContainer/VSync.text = "VSYNC = ON"
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
		$MarginContainer/VBoxContainer/VSync.text = "VSYNC = OFF"
