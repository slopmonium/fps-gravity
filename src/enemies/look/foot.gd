class_name Foot
extends RefCounted
## One foot of a crawler: the place where it stands, or how far it is on its way to the next one.

var home: Vector3 ## Where it is when the robot just stands, as seen from the robot.
var place: Vector3 ## Where it is in the world.
var normal := Vector3.UP ## Of what it stands on.
var lame := false ## It drags along the floor, and is slow.

var _from: Vector3
var _from_normal: Vector3
var _goal: Vector3
var _goal_normal: Vector3
var _meant: Vector3
var _time := 0.0
var _done := 1.0


func _init(at_home: Vector3) -> void:
	home = at_home


func is_stepping() -> bool:
	return _done < 1.0


## Is at its goal at once.
func arrive() -> void:
	place = _goal
	normal = _goal_normal
	_done = 1.0


func step(time: float) -> void:
	_from = place
	_from_normal = normal
	_time = time * (1.6 if lame else 1.0)
	_done = 0.0


## Where the step ends. It may still change while the foot is in the air.
## `meant` is where it would be if the floor were flat.
func aim(at: Vector3, on: Vector3, meant: Vector3) -> void:
	_goal = at
	_goal_normal = on
	_meant = meant


## How far it is from where it belongs by now.
func off(belongs: Vector3) -> float:
	return _meant.distance_to(belongs)


## Goes on with its step, `lift` high. Returns whether the foot has just come down.
func move(lift: Vector3, delta: float) -> bool:
	_done = minf(_done + delta / _time, 1.0)
	var along := smoothstep(0.0, 1.0, _done)
	place = _from.lerp(_goal, along) + lift * sin(PI * _done) * (0.15 if lame else 1.0)
	normal = _from_normal.lerp(_goal_normal, along).normalized()
	return _done >= 1.0
