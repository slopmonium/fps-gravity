class_name Screen
extends Control
## A menu. Its buttons are in `Actions`, and each stands for an action of the same name.

signal chosen(action: StringName)


func _ready() -> void:
	for button: Button in find_child("Actions").find_children("*", "Button", true, false):
		button.pressed.connect(func() -> void: chosen.emit(button.name))


func open() -> void:
	visible = true
	for button: Button in find_child("Actions").find_children("*", "Button", true, false):
		if button.visible and not button.disabled:
			button.grab_focus.call_deferred()
			return


func close() -> void:
	visible = false
