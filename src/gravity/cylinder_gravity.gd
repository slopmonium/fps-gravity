class_name CylinderGravity
extends GravityField
## Down is towards an axis, so that one can walk all the way around it.

var _origin: Vector3
var _axis: Vector3


func _init(origin: Vector3, axis: Vector3) -> void:
	_origin = origin
	_axis = axis.normalized()


func down_at(place: Vector3) -> Vector3:
	var from_axis := (place - _origin).slide(_axis)
	if from_axis.length_squared() < 1e-6:
		return _any_across() # On the axis itself every way out is as good as another.
	return -from_axis.normalized()


func _any_across() -> Vector3:
	return _axis.cross(Vector3.UP if absf(_axis.y) < 0.9 else Vector3.RIGHT).normalized()
