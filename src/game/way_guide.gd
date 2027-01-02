class_name WayGuide
extends Node
## Leads the player from a room that is done to the next one.

@export var run: Run
@export var station: Station
@export var player: Player
@export var marker: WayMarker

var _from: Room
var _door: Vector3
var _entrance: Vector3


func _ready() -> void:
	set_process(false)
	run.heading_to.connect(_on_heading)
	run.room_entered.connect(func(_index: int, _plan: RoomPlan) -> void: _stop())
	run.stopped.connect(_stop)


func _on_heading(index: int, _plan: RoomPlan) -> void:
	var before := posmod(index - 1, station.rooms.size())
	_from = station.rooms[before]
	_door = station.doors[before].global_position
	_entrance = station.entry(index).origin
	set_process(true)


func _stop() -> void:
	set_process(false)
	marker.goal = null


func _process(_delta: float) -> void:
	marker.goal = _door if _from.has_place(player.global_position) else _entrance
