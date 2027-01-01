class_name FlatGravity
extends GravityField
## The same down everywhere.

var _down: Vector3


func _init(down: Vector3) -> void:
	_down = down.normalized()


## Gravity for standing on a surface: opposite to its normal.
static func onto(normal: Vector3) -> FlatGravity:
	return FlatGravity.new(-normal)


func down_at(_place: Vector3) -> Vector3:
	return _down


func way(from: Vector3, to: Vector3) -> Vector3:
	return (to - from).slide(_down)
