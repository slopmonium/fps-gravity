class_name Bank
extends SkeletonModifier3D
## Leans a flying robot into the way it flies.

@export var robot: Robot
@export var bone := "body"
@export var most := 0.4 ## Radians, at `full_speed`.
@export var full_speed := 6.0

var _lean := Vector3.ZERO


func _process_modification_with_delta(delta: float) -> void:
	var skeleton := get_skeleton()
	var way := skeleton.global_basis.inverse() * robot.velocity / full_speed
	_lean = _lean.lerp(Vector3.UP.cross(way).limit_length(1.0) * most, 1.0 - exp(-5.0 * delta))
	if _lean.length_squared() < 1e-6:
		return
	var index := skeleton.find_bone(bone)
	var pose := skeleton.get_bone_global_pose(index)
	pose.basis = Basis(_lean.normalized(), _lean.length()) * pose.basis
	skeleton.set_bone_global_pose(index, pose)
