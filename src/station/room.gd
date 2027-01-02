class_name Room
extends Node3D
## One room of the station, as it comes out of Blender.

const LOOKS_LAYER := 2 ## The visual layer of rooms. It keeps lamps that are only for movable things off them.
const UNSEEN_LAYER := 4 ## For rooms that are there without being drawn. No camera shows it.

@export var low := Vector3.ZERO ## Its corners, in its own space.
@export var high := Vector3.ZERO
@export var clear_spot := Vector3.ZERO ## Near its middle, with nothing in the way. Also in its own space.

var _layers: Dictionary[MeshInstance3D, int] = {} ## Where its meshes are while the room is seen.

@onready var mirror: Mirror = $Mirror


func _ready() -> void:
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", false, false):
		_layers[mesh] = mesh.layers


## Keeps the room out of pictures, although light still bounces off it.
func set_unseen(unseen: bool) -> void:
	for mesh in _layers:
		mesh.layers = UNSEEN_LAYER if unseen else _layers[mesh]
	mirror.visible = not unseen # Its picture would be empty.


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
