class_name Hurtbox
extends Area3D
## A part of a body that bullets can hit.

signal struck(hit: Hit)

@export var factor := 1.0 ## More than 1 for weak spots.


func strike(hit: Hit) -> void:
	hit.damage *= factor
	struck.emit(hit)


func is_weak_spot() -> bool:
	return factor > 1.0
