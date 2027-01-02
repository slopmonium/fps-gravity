class_name Room
extends Node3D
## One room of the station, as it comes out of Blender.

const LOOKS_LAYER := 2 ## The visual layer of rooms. It keeps lamps that are only for movable things off them.

@export var low := Vector3.ZERO ## Its corners, in its own space.
@export var high := Vector3.ZERO
@export var clear_spot := Vector3.ZERO ## Near its middle, with nothing in the way. Also in its own space.

@onready var light: RoomLight = $Light
@onready var mirror: Mirror = $Mirror


## Whether a place in the world is inside. With `margin`, also a little outside.
func has_place(place: Vector3, margin := 0.0) -> bool:
	return AABB(low, high - low).grow(margin).has_point(to_local(place))


func middle() -> Vector3:
	return to_global((low + high) * 0.5)


func spawn_points(what: String) -> Array[SpawnPoint]:
	var points: Array[SpawnPoint] = []
	for child in find_children("*", "SpawnPoint", true, false):
		if (child as SpawnPoint).what == what:
			points.append(child)
	return points
