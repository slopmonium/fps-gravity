class_name Rescue
extends Node
## Brings the player back should they ever get out of the station.

@export var station: Station
@export var player: Player

var _safe := Transform3D.IDENTITY
var _lost := 0.0


func _physics_process(delta: float) -> void:
	if station.has_place(player.global_position):
		_lost = 0.0
		if player.is_on_floor():
			_safe = player.global_transform
		return
	_lost += delta
	if _lost > 0.5:
		_lost = 0.0
		player.place(_safe)
