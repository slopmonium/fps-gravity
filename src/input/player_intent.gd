class_name PlayerIntent
extends RefCounted
## What the player wants to do, whatever device they use. Devices write it, the game reads it.

var move := Vector2.ZERO ## Right and forward, at most of length 1.
var firing := false
var aiming_gravity := false ## Wants to see where gravity would go.

var _look := Vector2.ZERO
var _jump := false
var _switch := false


## Asks to turn the view, in radians: right and up are positive.
func look(by: Vector2) -> void:
	_look += by


func jump() -> void:
	_jump = true


func aim_gravity() -> void:
	aiming_gravity = true


func switch_gravity() -> void:
	aiming_gravity = false
	_switch = true


## The turn asked for since the last call.
func take_look() -> Vector2:
	var by := _look
	_look = Vector2.ZERO
	return by


func take_jump() -> bool:
	var asked := _jump
	_jump = false
	return asked


func take_switch() -> bool:
	var asked := _switch
	_switch = false
	return asked


func clear() -> void:
	move = Vector2.ZERO
	firing = false
	aiming_gravity = false
	_look = Vector2.ZERO
	_jump = false
	_switch = false
