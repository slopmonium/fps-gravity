class_name BoltLights
extends Node3D
## Lamps that fly along with the nearest bolts.

@export var lamp: PackedScene
@export var count := 12

var bolts: Bolts

var _lamps: Array[Node3D] = []


func _ready() -> void:
	for i in count:
		_lamps.append(lamp.instantiate())
		add_child(_lamps[i])


func _process(_delta: float) -> void:
	var places := bolts.places()
	if places.size() > count:
		var eye := get_viewport().get_camera_3d().global_position
		places.sort_custom(func(a: Vector3, b: Vector3) -> bool:
			return a.distance_squared_to(eye) < b.distance_squared_to(eye))
	for i in count:
		_lamps[i].visible = i < places.size()
		if i < places.size():
			_lamps[i].global_position = places[i]
