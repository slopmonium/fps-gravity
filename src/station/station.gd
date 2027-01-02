class_name Station
extends Node3D
## The rooms in a ring. Each has a door to a corridor that leads to the next one.

@export var rooms: Array[Room] = [] ## In the order of a run.
@export var corridors: Array[Room] = [] ## The one at `i` leads from room `i` to the next.
@export var doors: Array[Door] = [] ## The one at `i` is the way out of room `i`.


## Whom the doors open for.
func welcome(visitor: Node3D) -> void:
	for door in doors:
		door.visitor = visitor


func next(index: int) -> int:
	return (index + 1) % rooms.size()


func lock_all() -> void:
	for door in doors:
		door.locked = true


func unlock_all() -> void:
	for door in doors:
		door.locked = false


## Where to stand when coming into a room.
func entry(index: int) -> Transform3D:
	var point := rooms[index].spawn_points("player")[0]
	return point.global_transform.translated_local(Vector3.UP * 0.95)


func has_place(place: Vector3) -> bool:
	for area: Room in rooms + corridors:
		if area.has_place(place, 0.5):
			return true
	return false
