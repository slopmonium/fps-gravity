extends Node3D
## Shows one leaf of the door's model, also in mirrors, and drops the other.

@export var leaf := "Left"


func _ready() -> void:
	for child in get_children():
		if child is not MeshInstance3D:
			continue
		if child.name == leaf:
			child.layers |= Mirror.SHOWN_LAYER
		else:
			child.free()
