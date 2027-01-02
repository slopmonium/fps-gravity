@tool
class_name ModelSkin
extends Node
## Gives the materials of a robot, a door or the rifle their pictures: finishes and plates.

const GRAIN := 0.7 ## The player gets close to these.

@export var surfaces: Array[ShaderMaterial] = []


func _ready() -> void:
	for surface in surfaces:
		Finish.lay_on(surface, GRAIN)
		Tiles.lay_on(surface)
