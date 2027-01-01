class_name Gunner
extends Node
## Fires bursts of bolts from a robot's muzzles at the player.

signal aiming(time: float) ## A burst is about to begin.
signal fired(muzzle: Node3D)

@export var robot: Robot
@export var muzzles: Array[Node3D] = []
@export var reach := 30.0
@export var burst := 3
@export var burst_gap := 0.14
@export var pause := 1.6
@export var warning := 0.35 ## Seconds between `aiming` and the first bolt.
@export var speed := 20.0
@export var damage := 8.0
@export var spread := 2.0 ## Degrees.
@export var lead := 0.6 ## How much of the player's movement it takes into account.
@export var fan := 1 ## Bolts side by side in each shot.
@export var fan_angle := 7.0

var _wait := 0.0
var _left := 0
var _next_muzzle := 0


func _ready() -> void:
	_wait = pause * randf_range(0.4, 1.0)


func _physics_process(delta: float) -> void:
	if not robot.awake:
		return
	_wait -= delta
	if _wait > 0.0:
		return
	if _left > 0:
		_shoot()
		_left -= 1
		_wait = burst_gap if _left > 0 else pause * randf_range(0.75, 1.25)
	elif _can_reach():
		_left = burst
		_wait = warning
		aiming.emit(warning)
	else:
		_wait = 0.2


func _can_reach() -> bool:
	return robot.global_position.distance_to(robot.target.global_position) < reach and robot.sees_target()


func _shoot() -> void:
	var muzzle := muzzles[_next_muzzle % muzzles.size()]
	_next_muzzle += 1
	var from := muzzle.global_position
	var to := Lead.meet(from, robot.target.global_position, robot.target.velocity * lead, speed)
	var way := from.direction_to(to)
	var side := way.cross(robot.global_basis.y)
	side = side.normalized() if side.length_squared() > 1e-4 else robot.global_basis.x
	for i in fan:
		var turn := deg_to_rad(fan_angle * (i - (fan - 1) * 0.5))
		var wide := deg_to_rad(spread)
		var bent := way.rotated(side.cross(way), turn + randf_range(-wide, wide)).rotated(side, randf_range(-wide, wide))
		robot.bolts.fire(from, bent * speed, damage)
	fired.emit(muzzle)
