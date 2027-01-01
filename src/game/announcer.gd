class_name Announcer
extends Node
## Puts what happens in a run into words.

@export var run: Run
@export var hud: Hud


func _ready() -> void:
	run.room_entered.connect(func(_index: int, plan: RoomPlan) -> void:
		hud.banner.tell(plan.title.to_upper(), plan.hint, 4.0))
	run.room_cleared.connect(func(_index: int) -> void: hud.clear_wave())
	run.heading_to.connect(func(_index: int, plan: RoomPlan) -> void:
		hud.banner.tell("ROOM CLEAR", "The way to %s is open." % plan.title, 3.0))
