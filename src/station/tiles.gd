@tool
class_name Tiles
extends Object
## Modelled panels that repeat over large surfaces. A material gets those whose name its own begins with.

const SIZES: Dictionary[String, float] = {"wall": 6.0, "floor": 4.0, "armour": 0.9} ## In metres.

const _PICTURE := "res://assets/textures/%s_%s.webp"


## The panels that a material wants. Empty for plain ones.
static func wanted_by(material: Material) -> String:
	for tile in SIZES:
		if material.resource_name.begins_with(tile):
			return tile
	return ""


static func lay_on(material: ShaderMaterial) -> void:
	var tile := wanted_by(material)
	if tile == "":
		return
	material.set_shader_parameter("tile_size", SIZES[tile])
	# Imported pictures of this project.
	# godot-ci: keep none
	material.set_shader_parameter("tile_normal", load(_PICTURE % [tile, "normal"]))
	# godot-ci: keep none
	material.set_shader_parameter("tile_mask", load(_PICTURE % [tile, "mask"]))
