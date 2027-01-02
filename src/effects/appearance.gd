class_name Appearance
extends Effect
## The column of light in which a robot appears.

@export var column: MeshInstance3D

@onready var _fade := Fade.new(column)


func _show_at(moment: float) -> void:
	var width := sin(moment * PI)
	column.scale = Vector3(width, 1.0, width)
	_fade.leave(1.0 - moment * moment)
