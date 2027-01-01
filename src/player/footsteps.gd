class_name Footsteps
extends Node
## Notices each step that the player takes.

signal stepped

const STRIDE := 2.3 ## Metres.

@export var player: Player

var _walked := 0.0


func _physics_process(delta: float) -> void:
	if not player.is_on_floor():
		_walked = STRIDE * 0.5
		return
	_walked += player.velocity.slide(player.up_direction).length() * delta
	if _walked > STRIDE:
		_walked = 0.0
		stepped.emit()
