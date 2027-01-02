class_name Announcer
extends Node
## Puts what happens in a run or on a tour into words.

@export var run: Run
@export var tour: Tour
@export var hud: Hud


func _ready() -> void:
	run.room_entered.connect(func(_index: int, plan: RoomPlan) -> void:
		_name_room(plan))
	run.room_cleared.connect(func(_index: int) -> void: hud.clear_wave())
	run.heading_to.connect(func(_index: int, plan: RoomPlan) -> void:
		hud.banner.tell("ROOM CLEAR", "Next room: %s" % plan.title, 3.0))
	tour.room_entered.connect(func(index: int) -> void: _name_room(run.plans[index]))


func _name_room(plan: RoomPlan) -> void:
	hud.banner.tell(plan.title.to_upper(), "", 2.5)
