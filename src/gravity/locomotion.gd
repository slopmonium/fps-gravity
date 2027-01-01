class_name Locomotion
extends Resource
## How a walking body speeds up, slows down and steers in the air. Knows nothing of input or scenes.

@export var speed := 7.5
@export var ground_acceleration := 70.0
@export var air_acceleration := 22.0
@export var jump_speed := 7.5


## The next velocity. `wish` is where the body wants to go, at most of length 1, and `down` is gravity's way.
func step(velocity: Vector3, wish: Vector3, down: Vector3, grounded: bool, delta: float) -> Vector3:
	var falling := velocity.project(down)
	var across := velocity - falling
	if grounded and falling.dot(down) < 0.0:
		falling = Vector3.ZERO # The floor curves away below: stay on it instead of flying off.
	var target := wish.slide(down).limit_length(1.0) * speed
	var acceleration := ground_acceleration if grounded else air_acceleration
	if not grounded and target.is_zero_approx() and across.length() <= speed:
		acceleration *= 0.25 # Keep most of the momentum in the air, but not that of an old fall.
	across = across.move_toward(target, acceleration * delta)
	falling += down * PersonalGravity.STRENGTH * delta
	if falling.dot(down) > PersonalGravity.TOP_SPEED:
		falling = down * PersonalGravity.TOP_SPEED
	return across + falling


func jump(velocity: Vector3, down: Vector3) -> Vector3:
	return velocity.slide(down) - down * jump_speed
