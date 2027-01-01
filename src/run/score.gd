class_name Score
extends Node
## Points for destroyed robots, twice as many for those shot while falling.

signal changed(points: int)
signal scored(points: int, in_air: bool)

const IN_AIR := 2

@export var player: Player
@export var battle: Battle

var points := 0

var _at_room := 0


func _ready() -> void:
	battle.robot_destroyed.connect(_on_destroyed)


func reset() -> void:
	points = 0
	_at_room = 0
	changed.emit(points)


## Remembers the points at the start of a room, for a second try.
func mark() -> void:
	_at_room = points


func back_to_mark() -> void:
	points = _at_room
	changed.emit(points)


func _on_destroyed(robot: Robot) -> void:
	var in_air := player.is_airborne()
	var worth := robot.points * (IN_AIR if in_air else 1)
	points += worth
	scored.emit(worth, in_air)
	changed.emit(points)
