class_name ControlsHint
extends Label
## Says which keys to use until the player has switched gravity for the first time.

const DESKTOP := "WASD to move, mouse to aim and fire, Space to jump\nE to fall towards the surface you look at"
const TOUCH := "Left thumb moves, right thumb looks\nThe arrow button makes you fall towards the surface you look at"
const NOT_CAUGHT := "Click to take control"

var _touch := false
var _learned := false


func follow(player: Player) -> void:
	player.gravity_switched.connect(func(_target: GravityTarget) -> void: _learned = true)


func use_touch(yes: bool) -> void:
	_touch = yes


func _process(_delta: float) -> void:
	if not _touch and not Pointer.is_caught():
		text = NOT_CAUGHT
	elif _learned:
		text = ""
	else:
		text = TOUCH if _touch else DESKTOP
