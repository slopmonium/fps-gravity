class_name Battle
extends Node
## Sends the waves of one room, one after the other, until all robots are gone.

signal wave_started(number: int, total: int)
signal robots_left(count: int)
signal robot_appeared(robot: Robot)
signal robot_destroyed(robot: Robot)
signal won
signal stopped ## Before it was won.

const BETWEEN_WAVES := 2.5
const BETWEEN_ROBOTS := 0.45

@export var factory: RobotFactory

var _picker: SpawnPicker
var _waves: Array[Wave] = []
var _number := 0
var _waiting: Array[StringName] = []
var _alive := 0
var _pause := 0.0


func _ready() -> void:
	set_physics_process(false)


func begin(room: Room, waves: Array[Wave]) -> void:
	_picker = SpawnPicker.new(room)
	_waves = waves
	_number = 0
	_alive = 0
	_waiting.clear()
	_pause = 1.0
	set_physics_process(true)


func stop() -> void:
	set_physics_process(false)
	factory.clear()
	stopped.emit()


func _physics_process(delta: float) -> void:
	_pause -= delta
	if _pause > 0.0:
		return
	if not _waiting.is_empty():
		_send_next()
	elif _alive == 0:
		if _number < _waves.size():
			_start_wave()
		else:
			set_physics_process(false)
			won.emit()


func _start_wave() -> void:
	_waiting = _waves[_number].kinds()
	_number += 1
	_pause = 0.6
	wave_started.emit(_number, _waves.size())
	robots_left.emit(_waiting.size())


func _send_next() -> void:
	if _alive >= _waves[_number - 1].at_once:
		return
	var kind: StringName = _waiting.pop_front()
	var robot := factory.make(kind, _picker.pick(kind, factory.player.global_position))
	robot.destroyed.connect(_on_destroyed)
	_alive += 1
	_pause = BETWEEN_ROBOTS
	robot_appeared.emit(robot)


func _on_destroyed(robot: Robot) -> void:
	_alive -= 1
	robots_left.emit(_waiting.size() + _alive)
	robot_destroyed.emit(robot)
	if _alive == 0 and _waiting.is_empty():
		_pause = BETWEEN_WAVES if _number < _waves.size() else 1.0
