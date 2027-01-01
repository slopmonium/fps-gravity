class_name PointerHint
extends Label
## Asks for a click when the browser keeps the mouse pointer to itself. Fingers need no pointer.

var is_touch := false


func _process(_delta: float) -> void:
	visible = not is_touch and not Pointer.is_caught()
