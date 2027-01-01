class_name InputDevices
extends Node
## Lets the device that was used last write the player's intent: fingers, or mouse and keyboard.

signal changed(touch: bool)

@export var desktop: DesktopInput
@export var touch: TouchControls

var is_touch := false
var enabled := false: ## Whether the player can act at all.
	set(value):
		enabled = value
		_hand_over()

var _intent: PlayerIntent


func _ready() -> void:
	_use_touch(OS.has_feature("web_android") or OS.has_feature("web_ios"))


func serve(intent: PlayerIntent) -> void:
	_intent = intent
	desktop.intent = intent
	touch.intent = intent


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch and not is_touch:
		_use_touch(true)
	elif is_touch and event.device != InputEvent.DEVICE_ID_EMULATION \
			and (event is InputEventKey or event is InputEventMouseButton):
		_use_touch(false)


func _use_touch(yes: bool) -> void:
	is_touch = yes
	_hand_over()
	changed.emit(yes)


func _hand_over() -> void:
	if _intent:
		_intent.clear()
	desktop.process_mode = Node.PROCESS_MODE_INHERIT if enabled and not is_touch else Node.PROCESS_MODE_DISABLED
	touch.active = enabled and is_touch
