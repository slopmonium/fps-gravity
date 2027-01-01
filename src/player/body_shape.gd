class_name BodyShape
extends CollisionShape3D
## A capsule that rolls up into a ball while its body turns, so that it never swings through a wall.

const TALL := 1.8
const GROW_SPEED := 6.0 ## m/s


func _ready() -> void:
	shape = shape.duplicate()


## Call once per physics frame. Returns how much the lower end moved down.
func fit(aligned: bool, delta: float) -> float:
	var capsule := shape as CapsuleShape3D
	var before := capsule.height
	var wanted := TALL if aligned else capsule.radius * 2.0
	# Curling up is instant, standing up takes a moment.
	capsule.height = move_toward(before, wanted, GROW_SPEED * delta) if wanted > before else wanted
	return (capsule.height - before) * 0.5
