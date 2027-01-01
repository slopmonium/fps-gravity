class_name ViewRig
extends Node3D
## The player's eyes. Follows the body smoothly, and turns with it when gravity changes.

const MAX_PITCH := deg_to_rad(89.0)
const LEVEL_TIME := 0.35

@export var body: Node3D
@export var eye_height := 0.72

var _upright := Basis.IDENTITY
var _pitch := 0.0
var _level_speed := 0.0


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	face(body.global_basis)


func _process(_delta: float) -> void:
	_follow(body.get_global_transform_interpolated())


func _physics_process(delta: float) -> void:
	_pitch = move_toward(_pitch, 0.0, _level_speed * delta)
	if _pitch == 0.0:
		_level_speed = 0.0


## Looks level along a body's front, at once.
func face(direction: Basis) -> void:
	_upright = direction.orthonormalized()
	_pitch = 0.0
	_level_speed = 0.0


## Turns the view, in radians: right and up are positive.
func look(by: Vector2) -> void:
	_upright = Basis(_upright.y, -by.x) * _upright
	_pitch = clampf(_pitch + by.y, -MAX_PITCH, MAX_PITCH)


## Brings the view back to the horizon within a moment.
func level() -> void:
	_level_speed = absf(_pitch) / LEVEL_TIME


## Ahead, along the floor.
func heading() -> Vector3:
	return -_upright.z


## Where a stick or keys point to in the world.
func along_floor(move: Vector2) -> Vector3:
	return _upright.x * move.x - _upright.z * move.y


func _follow(where: Transform3D) -> void:
	_upright = Upright.turned(_upright, where.basis.y, PI, heading())
	global_transform = Transform3D(
			_upright * Basis(Vector3.RIGHT, _pitch), where.origin + _upright.y * eye_height)
