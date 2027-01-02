class_name Sway
extends SkeletonModifier3D
## Hangs a bone on springs, so that hits, shots and steps push the robot's body around.

@export var bone := "body"
@export var weight := 1.0 ## The heavier, the less it moves.
@export var stiffness := 13.0

var _shift: Array[Spring] = []
var _lean: Array[Spring] = []


func _ready() -> void:
	for axis in 3:
		_shift.append(Spring.new(stiffness))
		_lean.append(Spring.new(stiffness))


## Flinches away from a blow.
func flinch(hit: Hit) -> void:
	_push(hit.point, hit.direction * 1.1, 9.0)


## Shots push it back.
func kick(muzzle: Node3D) -> void:
	_push(muzzle.global_position, get_skeleton().global_basis.z, 2.5)


## Sags a little on each step, and much more on a broken leg.
func step(foot: Vector3, limping: bool) -> void:
	_push(foot, -get_skeleton().global_basis.y * (1.8 if limping else 0.25), 1.6)


## `way` is how fast it is pushed, `turning` how much of that turns it.
func _push(at: Vector3, way: Vector3, turning: float) -> void:
	var inside := get_skeleton().global_transform.affine_inverse()
	var push := inside.basis * way / weight
	var arm := inside * at - get_skeleton().get_bone_global_rest(_index()).origin
	var turn := arm.limit_length(1.0).cross(push) * turning
	for axis in 3:
		_shift[axis].push(push[axis])
		_lean[axis].push(turn[axis])


func _process_modification_with_delta(delta: float) -> void:
	var shift := Vector3.ZERO
	var lean := Vector3.ZERO
	for axis in 3:
		shift[axis] = _shift[axis].step(delta)
		lean[axis] = _lean[axis].step(delta)
	var pose := get_skeleton().get_bone_global_pose(_index())
	pose.origin += shift
	if lean.length_squared() > 1e-8:
		pose.basis = Basis(lean.normalized(), lean.length()) * pose.basis
	get_skeleton().set_bone_global_pose(_index(), pose)


func _index() -> int:
	return get_skeleton().find_bone(bone)
