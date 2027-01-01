class_name Shield
extends Node
## Takes damage before health does, and comes back after a while without any.

signal changed(current: float, most: float)
signal broke
signal recharging

@export var most := 60.0
@export var delay := 2.5
@export var recharge := 25.0 ## Per second.

var current: float

var _wait := 0.0


func _ready() -> void:
	current = most


func _physics_process(delta: float) -> void:
	if current >= most:
		return
	if _wait > 0.0:
		_wait -= delta
		if _wait <= 0.0:
			recharging.emit()
		return
	current = minf(most, current + recharge * delta)
	changed.emit(current, most)


## Takes what it can, and returns the damage that is left over.
func absorb(amount: float) -> float:
	_wait = delay
	var taken := minf(current, amount)
	if taken > 0.0:
		current -= taken
		changed.emit(current, most)
		if current <= 0.0:
			broke.emit()
	return amount - taken


func refill() -> void:
	_wait = 0.0
	current = most
	changed.emit(current, most)
