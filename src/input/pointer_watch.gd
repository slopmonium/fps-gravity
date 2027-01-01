class_name PointerWatch
extends Node
## Notices when the browser frees the pointer, which it does for the Escape key without telling the game.

signal lost

var _was_caught := false


func _process(_delta: float) -> void:
	var caught := Pointer.is_caught()
	if _was_caught and not caught:
		lost.emit()
	_was_caught = caught
