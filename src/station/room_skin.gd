@tool
class_name RoomSkin
extends Node
## Gives a room's materials their pictures: baked light, reflections, panels and finishes.
## It does so when the game runs, as Godot imports rooms and pictures in any order.

const GRAIN := 1.6 ## Walls are mostly seen from some metres away.

@export var pictures := "" ## Where the room's own pictures are, without "_light.webp".
@export var surfaces: Array[ShaderMaterial] = []


func _ready() -> void:
	if Engine.is_editor_hint() and not is_inside_tree():
		return
	# Both are imported pictures of this project.
	# godot-ci: keep none
	var light: Texture2D = load(pictures + "_light.webp")
	# godot-ci: keep none
	var around: Texture2D = load(pictures + "_around.webp")
	for surface in surfaces:
		surface.set_shader_parameter("light_map", light)
		surface.set_shader_parameter("surroundings", around)
		Finish.lay_on(surface, GRAIN)
		Tiles.lay_on(surface)
