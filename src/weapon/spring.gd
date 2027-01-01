class_name Spring
extends RefCounted
## Something that is pushed away and comes back to rest without swinging.
## It is solved exactly, so it stays calm however long a frame takes.

var _stiffness: float
var _place := 0.0
var _speed := 0.0


func _init(stiffness: float) -> void:
	_stiffness = stiffness


func push(speed: float) -> void:
	_speed += speed


## Moves on and returns how far it is from rest.
func step(delta: float) -> float:
	var left := exp(-_stiffness * delta)
	var pull := _speed + _stiffness * _place
	_place = (_place + pull * delta) * left
	_speed = (_speed - _stiffness * pull * delta) * left
	return _place
