class_name Bot
extends Node
## Plays the game through the player's intent, as an input device would.

var player: Player
var run: Run
var station: Station
var robots: Node

var _blind := 0.0
var _strafe := 1.0
var _time := 0.0
var _stuck := 0.0
var _heading := false
var _idle := 0.0 ## Since the last thing that worked.
var _wander := 0.0
var _cornered := 0.0


func _ready() -> void:
	run.heading_to.connect(func(_i: int, _p: RoomPlan) -> void: _heading = true)
	run.room_entered.connect(func(_i: int, _p: RoomPlan) -> void: _heading = false)
	(player.get_node("Rifle") as Rifle).fired.connect(func(_end: Vector3, _normal: Vector3, struck: Hurtbox) -> void:
		if struck:
			_idle = 0.0)


func _physics_process(delta: float) -> void:
	_time += delta
	player.intent.firing = false
	player.intent.move = Vector2.ZERO
	_idle += delta
	_wander -= delta
	if _idle > 10.0: # Whatever it is, try it from somewhere else.
		_idle = 0.0
		_escape()
	if _wander > 0.0:
		player.intent.move = Vector2(0, 1)
	elif _heading:
		_travel(delta)
	else:
		_fight(delta)


func _escape() -> void:
	_wander = 1.0
	player.view.look(Vector2(randf_range(-PI, PI), randf_range(0.2, 1.0)))
	player.intent.switch_gravity()


func _fight(delta: float) -> void:
	var foe := _nearest()
	if foe == null:
		return
	_look_at(foe.heart.global_position)
	if fmod(_time, 1.6) < delta:
		_strafe = -_strafe
	# Keep some distance, as a person would, and jump to another wall when cornered.
	var apart := foe.global_position.distance_to(player.global_position)
	_cornered = _cornered + delta if apart < 5.0 else 0.0
	if _cornered > 0.8:
		_cornered = 0.0
		_escape()
	player.intent.move = Vector2(_strafe, clampf((apart - 9.0) * 0.3, -1.0, 1.0)).limit_length()
	if foe.sees_target():
		_blind = 0.0
		player.intent.firing = player.get_node("Rifle/Heat").heat < 0.85
	else:
		_blind += delta
		# Walk towards it. If that does not help, fall towards it.
		_walk(player.gravity.field.way(player.global_position, foe.global_position))
		if _blind > 3.0:
			_blind = 0.0
			player.intent.switch_gravity()


## Falls in the direction of the corridor: first onto the wall with the door, then through it.
func _travel(delta: float) -> void:
	var before := posmod(run.index - 1, station.rooms.size())
	var door := station.doors[before]
	var way := -door.global_basis.z
	if player.gravity.down_at(player.global_position).angle_to(way) > 0.1:
		_look_at(player.view.global_position + way)
		_stuck += delta
		var aimed := player.aimed_gravity()
		if aimed and aimed.cylinder == null and aimed.normal.angle_to(-way) < 0.1:
			if _stuck > 0.3:
				_stuck = 0.0
				player.intent.switch_gravity()
		else: # Something is in between: go where the door is straight ahead.
			if aimed and aimed.cylinder:
				player.intent.move = Vector2(1, 0)
			else:
				_walk(player.gravity.field.way(player.global_position, door.global_position).slide(way))
			if _stuck > 2.0:
				_stuck = 0.0
				player.intent.jump()
		return
	var goal := (door.global_position - player.global_position).slide(way)
	if goal.length() > 0.3:
		_look_at(player.view.global_position + goal)
		player.intent.move = Vector2(0, clampf(goal.length() * 0.4, 0.1, 1.0))
	_stuck = _stuck + delta if player.velocity.length() < 1.0 else 0.0
	if _stuck > 0.5:
		_stuck = 0.0
		player.intent.jump()


func _walk(way: Vector3) -> void:
	var local := player.view.global_basis.inverse() * way
	player.intent.move = Vector2(local.x, -local.z).limit_length()


func _nearest() -> Robot:
	var best: Robot = null
	for robot: Robot in robots.get_children():
		if robot.health.is_dead():
			continue
		if best == null or _cost(robot) < _cost(best):
			best = robot
	return best


func _cost(robot: Robot) -> float:
	return robot.global_position.distance_to(player.global_position) + (0.0 if robot.sees_target() else 100.0)


func _look_at(place: Vector3) -> void:
	var view := player.view
	var right := view.along_floor(Vector2.RIGHT)
	var ahead := view.heading()
	var up := right.cross(ahead)
	var way := view.global_position.direction_to(place)
	var flat := Vector2(way.dot(right), way.dot(ahead))
	var yaw := atan2(flat.x, flat.y) if flat.length() > 0.01 else 0.0
	var pitch := atan2(way.dot(up), flat.length()) - asin(clampf(-view.global_basis.z.dot(up), -1.0, 1.0))
	player.intent.look(Vector2(yaw, pitch) * 0.8)
