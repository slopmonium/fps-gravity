class_name Tour
extends Node
## A walk through the station without a fight: all doors are open, and it tells which room the player comes into.

signal started
signal room_entered(index: int)
signal ended

const INSIDE := 0.5 ## Metres from the edge of a room, so that standing in a doorway does not count.

@export var station: Station
@export var player: Player

var _index := -1


func _ready() -> void:
	set_physics_process(false)


func start() -> void:
	_index = -1
	station.unlock_all()
	set_physics_process(true)
	started.emit()


func stop() -> void:
	if not is_physics_processing():
		return
	set_physics_process(false)
	station.lock_all()
	ended.emit()


func _physics_process(_delta: float) -> void:
	for i in station.rooms.size():
		if i != _index and station.rooms[i].has_place(player.global_position, -INSIDE):
			_index = i
			room_entered.emit(i)
			return
