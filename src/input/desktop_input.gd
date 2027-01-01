class_name DesktopInput
extends Node
## Mouse and keyboard.

const TURN := 0.0022 ## Radians for each dot of the mouse.

var intent: PlayerIntent


func _unhandled_input(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return # A finger that pretends to be a mouse.
	if event is InputEventMouseMotion:
		if Pointer.is_caught():
			var by: Vector2 = event.screen_relative * TURN * Settings.value(&"mouse_speed")
			intent.look(Vector2(by.x, by.y if Settings.value(&"invert_y") else -by.y))
	elif event.is_action_pressed(&"fire"):
		if Pointer.is_caught():
			intent.firing = true
		else:
			Pointer.catch()
	elif event.is_action_released(&"fire"):
		intent.firing = false
	elif event.is_action_pressed(&"jump"):
		intent.jump()
	elif event.is_action_pressed(&"switch_gravity"):
		intent.aim_gravity()
	elif event.is_action_released(&"switch_gravity") and intent.aiming_gravity:
		intent.switch_gravity()


func _process(_delta: float) -> void:
	intent.move = Input.get_vector(&"move_left", &"move_right", &"move_back", &"move_forward")
