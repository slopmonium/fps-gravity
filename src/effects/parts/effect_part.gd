@abstract
class_name EffectPart
extends Node3D
## One thing to see in a burst, with a time of its own.

@export var delay := 0.0 ## Seconds after the burst began.
@export var lasts := 0.3 ## Seconds.


## Called each time the burst is played. Parts that look different every time choose how here.
func start() -> void:
	pass


func show_after(seconds: float) -> void:
	var moment := (seconds - delay) / lasts
	visible = moment >= 0.0 and moment < 1.0
	if visible:
		_show_at(moment)


## Draws this part at a moment from 0 to 1.
@abstract func _show_at(moment: float) -> void
