class_name SpawnPicker
extends RefCounted
## Chooses places for robots: of the right kind, not next to the player and not where one just appeared.

const HEIGHTS: Dictionary[StringName, float] = {&"walker": 0.5, &"warden": 1.5} ## Above the floor.
const TOO_CLOSE := 7.0

var _room: Room
var _used: Array[SpawnPoint] = []


func _init(room: Room) -> void:
	_room = room


func pick(kind: StringName, player: Vector3) -> Transform3D:
	var points := _room.spawn_points(kind)
	points.shuffle()
	points.sort_custom(func(a: SpawnPoint, b: SpawnPoint) -> bool: return _cost(a, player) < _cost(b, player))
	var chosen := points[0]
	_used.erase(chosen)
	_used.append(chosen)
	return chosen.global_transform.translated_local(Vector3.UP * HEIGHTS.get(kind, 0.0))


func _cost(point: SpawnPoint, player: Vector3) -> int:
	var cost := _used.find(point) + 1
	if point.global_position.distance_to(player) < TOO_CLOSE:
		cost += 100
	return cost
