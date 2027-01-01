class_name Screens
extends Control
## All menus. One is open at a time. A button named like a menu opens it, and `Back` returns.

signal chosen(action: StringName)

var _opened: Array[Screen] = []


func _ready() -> void:
	for screen: Screen in get_children():
		screen.visible = false
		screen.chosen.connect(_on_chosen)


## Opens a menu that has none to go back to.
func open_only(which: StringName) -> Screen:
	close()
	return _open(which)


func close() -> void:
	for screen in _opened:
		screen.close()
	_opened.clear()


## Returns to the menu before this one. False if there is none.
func back() -> bool:
	if _opened.size() < 2:
		return false
	var left: Screen = _opened.pop_back()
	left.close()
	_opened[-1].open()
	return true


func _open(which: StringName) -> Screen:
	if not _opened.is_empty():
		_opened[-1].close()
	var screen: Screen = get_node(NodePath(which))
	_opened.append(screen)
	screen.open()
	return screen


func _on_chosen(action: StringName) -> void:
	if action == &"Back":
		back()
	elif has_node(NodePath(action)):
		_open(action)
	else:
		chosen.emit(action)
