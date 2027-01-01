@abstract
class_name Effect
extends Node3D
## Something short to look at. It is made once and played many times.

@export var time := 0.5

var _age := INF


func _ready() -> void:
	visible = false


func play() -> void:
	_age = 0.0
	visible = true
	for child in get_children():
		if child is CPUParticles3D:
			(child as CPUParticles3D).restart()
	_show_at(0.0)


func _process(delta: float) -> void:
	if not visible:
		return
	_age += delta
	if _age >= time:
		visible = false
	else:
		_show_at(_age / time)


## Draws the effect at a moment from 0 to 1.
@abstract func _show_at(moment: float) -> void
