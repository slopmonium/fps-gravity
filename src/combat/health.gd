class_name Health
extends Node
## Hit points that only come back when something heals them.

signal changed(current: float, most: float)
signal hurt(amount: float)
signal died

@export var most := 100.0

var current: float


func _ready() -> void:
	current = most


func is_dead() -> bool:
	return current <= 0.0


func is_full() -> bool:
	return current >= most


func lose(amount: float) -> void:
	if is_dead() or amount <= 0.0:
		return
	current = maxf(0.0, current - amount)
	changed.emit(current, most)
	hurt.emit(amount)
	if is_dead():
		died.emit()


func heal(amount: float) -> void:
	if is_dead():
		return
	current = minf(most, current + amount)
	changed.emit(current, most)


func refill() -> void:
	current = most
	changed.emit(current, most)
