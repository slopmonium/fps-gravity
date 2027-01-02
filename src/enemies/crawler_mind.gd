class_name CrawlerMind
extends Node
## Walks on any surface, and takes over the player's gravity when it cannot reach them on its own.

signal leaping(time: float) ## It is about to let go of its floor.
signal biting(time: float) ## Its jaws are about to close.
signal bit

@export var robot: Robot
@export var gravity: PersonalGravity
@export var locomotion: Locomotion
@export var close := 2.0 ## At this distance it stops and bites.
@export var bite_damage := 12.0
@export var bite_pause := 1.1
@export var leap_warning := 0.55
@export var leap_pause := 3.5

const BITE_WARNING := 0.25

var _righting := Upright.new()
var _bite_wait := 0.0
var _closing := -1.0
var _leap_wait := 0.0
var _letting_go := -1.0
var _stuck := 0.0
var _around := 1.0


func _ready() -> void:
	_leap_wait = randf_range(1.0, leap_pause)


func _physics_process(delta: float) -> void:
	var down := gravity.down_at(robot.global_position)
	var to_player := robot.target.global_position - robot.global_position
	var wish := Vector3.ZERO
	if robot.awake:
		_think_of_leaping(to_player, down, delta)
		if _letting_go < 0.0:
			wish = _way_ahead(down)
		_bite(to_player, delta)
	_move(wish, down, delta)
	_face(wish if wish != Vector3.ZERO else to_player, down, delta)


## Takes over the player's gravity if that is another one. The player may be on a wall, a ceiling or a tube.
func _think_of_leaping(to_player: Vector3, down: Vector3, delta: float) -> void:
	if _letting_go >= 0.0:
		_letting_go -= delta
		if _letting_go < 0.0:
			gravity.switch_to(robot.target.gravity.field)
			_leap_wait = leap_pause * randf_range(0.8, 1.3)
		return
	_leap_wait -= delta
	var same_floor := down.dot(robot.target.gravity.down_at(robot.global_position)) > 0.9
	var height := absf(to_player.dot(down))
	if _leap_wait <= 0.0 and robot.is_on_floor() and (not same_floor or height > 4.0 and not robot.target.is_airborne()):
		_letting_go = leap_warning
		leaping.emit(leap_warning)


func _way_ahead(down: Vector3) -> Vector3:
	var along := gravity.field.way(robot.global_position, robot.target.global_position)
	if along.length() < close:
		return Vector3.ZERO
	var way := along.normalized()
	# Blocked by a crate or a colleague: go around it for a while.
	if _stuck > 0.0:
		way = way.rotated(down, _around * 1.2)
	return way


func _move(wish: Vector3, down: Vector3, delta: float) -> void:
	robot.up_direction = -down
	robot.velocity = locomotion.step(robot.velocity, wish, down, robot.is_on_floor(), delta)
	var wanted := robot.velocity.slide(down).length()
	robot.move_and_slide()
	_stuck -= delta
	if wish != Vector3.ZERO and robot.is_on_wall() and robot.get_real_velocity().slide(down).length() < wanted * 0.5:
		if _stuck <= 0.0:
			_around = [-1.0, 1.0].pick_random()
		_stuck = 0.6
		if robot.is_on_floor():
			robot.velocity = locomotion.jump(robot.velocity, down)


func _face(way: Vector3, down: Vector3, delta: float) -> void:
	var basis := _righting.step(robot.global_basis, -down, -robot.global_basis.z, delta)
	way = way.slide(basis.y)
	if way.length_squared() > 0.01:
		var turn := (-basis.z).signed_angle_to(way, basis.y)
		basis = Basis(basis.y, clampf(turn, -5.0 * delta, 5.0 * delta)) * basis
	robot.global_basis = basis.orthonormalized()


func _bite(to_player: Vector3, delta: float) -> void:
	var near := to_player.length() < close + 0.6
	_bite_wait -= delta
	if _closing >= 0.0:
		_closing -= delta
		if _closing < 0.0 and near:
			bit.emit()
			robot.target.armour.boxes[0].strike(
					Hit.new(bite_damage, robot.target.global_position, to_player.normalized()))
	elif _bite_wait <= 0.0 and near:
		_bite_wait = bite_pause
		_closing = BITE_WARNING
		biting.emit(BITE_WARNING)
