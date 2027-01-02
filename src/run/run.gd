class_name Run
extends Node
## One way through the station: which room is next, when its battle begins, and what comes after the last.

signal heading_to(index: int, plan: RoomPlan) ## The way to this room is open.
signal room_entered(index: int, plan: RoomPlan)
signal room_cleared(index: int)
signal campaign_won
signal stopped ## Before the next room was reached or won.

@export var station: Station
@export var battle: Battle
@export var player: Player
@export var plans: Array[RoomPlan] = []
@export var endless: EndlessPlan

var index := 0
var is_endless := false
var rooms_cleared := 0 ## Since the start, or since endless mode began.

var _plan: RoomPlan
var _waiting_for_player := false


func _ready() -> void:
	battle.won.connect(_on_won)


## Starts at a room, with the player in it.
func start(at_index: int, without_end := false) -> void:
	is_endless = without_end
	rooms_cleared = 0
	station.lock_all()
	_expect(at_index)


## Fights for the current room again.
func retry() -> void:
	battle.stop()
	station.lock_all()
	_expect(index)


func stop() -> void:
	_waiting_for_player = false
	battle.stop()
	stopped.emit()


## Goes on after the campaign was won, through the same rooms again and again.
func go_endless() -> void:
	is_endless = true
	rooms_cleared = 0
	_open_way_on()


func _physics_process(_delta: float) -> void:
	# A little inside, so that the door can close behind the player.
	if _waiting_for_player and station.rooms[index].has_place(player.global_position, -0.9):
		_waiting_for_player = false
		station.lock_all()
		room_entered.emit(index, _plan)
		battle.begin(station.rooms[index], _plan.waves)


func _expect(room: int) -> void:
	index = room
	_plan = endless.plan_for(rooms_cleared) if is_endless else plans[index]
	_waiting_for_player = true


func _on_won() -> void:
	rooms_cleared += 1
	room_cleared.emit(index)
	if not is_endless and index == plans.size() - 1:
		campaign_won.emit()
	else:
		_open_way_on()


func _open_way_on() -> void:
	station.doors[index].locked = false
	_expect(station.next(index))
	heading_to.emit(index, _plan)
