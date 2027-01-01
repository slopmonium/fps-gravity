class_name PersonalGravity
extends Node
## The gravity that one body feels, and when it may be switched.

signal switched(field: GravityField)

const STRENGTH := 20.0 ## m/s²
const TOP_SPEED := 32.0 ## Fastest fall, m/s.

@export var cooldown := 0.25

var field: GravityField = FlatGravity.new(Vector3.DOWN)

var _wait := 0.0


func _physics_process(delta: float) -> void:
	_wait = maxf(0.0, _wait - delta)


func can_switch() -> bool:
	return _wait <= 0.0


func switch_to(next: GravityField) -> bool:
	if not can_switch():
		return false
	_wait = cooldown
	field = next
	switched.emit(field)
	return true


## Sets gravity without a switch, such as at the start.
func reset(next: GravityField) -> void:
	_wait = 0.0
	field = next


func down_at(place: Vector3) -> Vector3:
	return field.down_at(place)
