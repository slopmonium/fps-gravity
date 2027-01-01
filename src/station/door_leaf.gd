extends Node3D
## Shows one leaf of the door's model and drops the other.

@export var leaf := "Left"


func _ready() -> void:
	for child in get_children():
		if child is MeshInstance3D and child.name != leaf:
			child.free()
