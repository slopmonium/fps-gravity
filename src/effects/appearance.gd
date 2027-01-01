class_name Appearance
extends Effect
## The column of light in which a robot appears.

@export var column: MeshInstance3D


func _show_at(moment: float) -> void:
	var width := sin(moment * PI)
	column.scale = Vector3(width, 1.0, width)
	column.transparency = moment * moment
