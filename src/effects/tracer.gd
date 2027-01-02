class_name Tracer
extends Effect
## The line of light that a shot leaves.

@export var line: MeshInstance3D

var _length := 1.0

@onready var _fade := Fade.new(line)


func span(from: Vector3, to: Vector3) -> void:
	_length = maxf(0.1, from.distance_to(to))
	line.scale.z = _length
	line.position.z = -_length * 0.5


func _show_at(moment: float) -> void:
	line.scale.x = 1.0 - moment
	line.scale.y = 1.0 - moment
	_fade.leave(1.0 - moment)
