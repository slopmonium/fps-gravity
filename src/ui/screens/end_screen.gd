class_name EndScreen
extends Screen
## How a run ended, and what to do about it.

@onready var _title: Label = find_child("Title")
@onready var _text: Label = find_child("Text")
@onready var _points: Label = find_child("Points")
@onready var _best: Label = find_child("Best")
@onready var _retry: Button = find_child("Retry")
@onready var _keep_going: Button = find_child("KeepGoing")


func tell_fallen(points: int) -> void:
	_tell("You are down", "The room starts over with the points you brought.", points, "")
	_offer(_retry, "Try this room again")


func tell_endless(points: int, best: int, is_record: bool, rooms: int) -> void:
	_tell("You are down", "You cleared %d %s." % [rooms, "room" if rooms == 1 else "rooms"], points, _compare(best, is_record))
	_offer(_retry, "Go again")


func tell_won(points: int, best: int, is_record: bool) -> void:
	_tell("The station is yours", "More robots are on their way. Endless mode is open.", points, _compare(best, is_record))
	_offer(_keep_going, "Keep going")


func _tell(title: String, text: String, points: int, best: String) -> void:
	_title.text = title
	_text.text = text
	_points.text = str(points)
	_best.text = best
	_best.visible = best != ""


func _compare(best: int, is_record: bool) -> String:
	return "A new record" if is_record else "Your best is %d" % best


func _offer(button: Button, text: String) -> void:
	for other: Button in [_retry, _keep_going]:
		other.visible = other == button
	button.text = text
	button.grab_focus.call_deferred()
