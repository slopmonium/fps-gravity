class_name GameWindow
extends Node
## The game's window on computers: whether it fills the screen, and how many pictures it shows per second.

const KEYS: Array[StringName] = [&"full_screen", &"v_sync", &"frame_limit"]


func _ready() -> void:
	if not OS.has_feature("pc"):
		queue_free()
		return
	Settings.changed.connect(_use)
	for key in KEYS:
		# Filling the screen would be in the way of those who work on the game.
		if key != &"full_screen" or not OS.has_feature("editor"):
			_use(key)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed(&"toggle_full_screen"):
		Settings.set_value(&"full_screen", not Settings.value(&"full_screen"))
		Settings.write()
		get_viewport().set_input_as_handled()


func _use(key: StringName) -> void:
	match key:
		&"full_screen":
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if Settings.value(key) \
					else DisplayServer.WINDOW_MODE_WINDOWED)
		&"v_sync":
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if Settings.value(key) \
					else DisplayServer.VSYNC_DISABLED)
		&"frame_limit":
			Engine.max_fps = Settings.value(key)
