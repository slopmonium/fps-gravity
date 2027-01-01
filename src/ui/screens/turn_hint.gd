class_name TurnHint
extends Control
## Covers the screen of a phone that is held upright.

signal shown


func _ready() -> void:
	get_viewport().size_changed.connect(_look)
	_look()


func _look() -> void:
	var window := get_window().size
	var upright := window.y > window.x and DisplayServer.is_touchscreen_available()
	if upright and not visible:
		shown.emit()
	visible = upright
