class_name Pointer
## The mouse pointer: caught while playing, free in menus.


static func catch() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


static func release() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


static func is_caught() -> bool:
	return Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
