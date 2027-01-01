class_name DroneMind
extends Node
## Hovers around the player at a distance, in any direction, and never stays long.

@export var robot: Robot
@export var nearest := 6.0
@export var farthest := 12.0
@export var speed := 6.5
@export var acceleration := 14.0
@export var patience := Vector2(1.6, 3.4) ## Seconds at one place, at least and at most.

var _goal: Vector3
var _wait := 0.0


func _ready() -> void:
	_goal = robot.global_position


func _physics_process(delta: float) -> void:
	if not robot.awake:
		return
	_wait -= delta
	if _wait <= 0.0:
		_choose_goal()
	var way := _goal - robot.global_position
	var wanted := way.limit_length(1.0) * speed + _keep_apart()
	robot.velocity = robot.velocity.move_toward(wanted, acceleration * delta)
	if robot.move_and_slide() and way.length() > 1.5:
		_wait = minf(_wait, 0.3) # Something is in the way: go elsewhere.
	_face_player(delta)


func _choose_goal() -> void:
	_wait = randf_range(patience.x, patience.y)
	var world := robot.get_world_3d()
	var player := robot.target.global_position
	for attempt in 8:
		var place := player + _any_way() * randf_range(nearest, farthest)
		if Sight.is_clear(world, player, place) and Sight.is_clear(world, robot.global_position, place):
			_goal = place
			return
	# No good place around the player can be reached straight away: get closer along the line of sight.
	_goal = robot.global_position.lerp(player, 0.4) + _any_way() * 2.0


func _any_way() -> Vector3:
	return Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)).normalized()


func _keep_apart() -> Vector3:
	var push := Vector3.ZERO
	for other: Node3D in get_tree().get_nodes_in_group(AimAssist.TARGETS):
		var gap := robot.global_position - other.global_position
		if other != robot and gap.length_squared() < 4.0 and gap.length_squared() > 0.01:
			push += gap.normalized() * (2.0 - gap.length()) * 3.0
	return push


func _face_player(delta: float) -> void:
	var way := robot.global_position.direction_to(robot.target.global_position)
	var up := robot.global_basis.y if absf(way.dot(robot.global_basis.y)) < 0.95 else robot.global_basis.z
	var wanted := Basis.looking_at(way, up)
	robot.global_basis = robot.global_basis.orthonormalized().slerp(wanted, 1.0 - exp(-6.0 * delta))
