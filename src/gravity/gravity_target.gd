class_name GravityTarget
extends RefCounted
## A place where gravity could be switched to.

var point: Vector3
var normal: Vector3
var cylinder: GravityCylinder ## Null for a flat surface.


func _init(at: Vector3, facing: Vector3, around: GravityCylinder = null) -> void:
	point = at
	normal = facing
	cylinder = around


func field() -> GravityField:
	return cylinder.field() if cylinder else FlatGravity.onto(normal)
