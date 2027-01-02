@tool
class_name Finish
extends Object
## The pictures that show what a material feels like from close up. A material in Blender names its finish in the
## custom property "finish": that is the name of a picture in assets/textures, which comes from art/textures.

const STICKERS := "stickers" ## Draws labels, screws and vents from a sheet.

const _PICTURE := "res://assets/textures/%s.webp"
const _KEY := &"finish"


## The name of the finish that a material from Blender wants. Empty for plain ones.
static func wanted_by(source: Material) -> String:
	var extras: Dictionary = source.get_meta("extras", {}) if source else {}
	return extras.get("finish", "")


## Remembers the finish of a material. `lay_on` gives it the pictures when the game runs,
## as Godot imports models and pictures in any order.
static func choose(material: ShaderMaterial, finish: String) -> void:
	if finish == "":
		return
	material.set_meta(_KEY, finish)
	material.set_shader_parameter("grained", finish != STICKERS)
	if finish == STICKERS:
		material.render_priority = -1 # Shots and smoke are drawn over stickers.


## `scale` is how much larger than in reality the grain is, so that it also shows from further away.
static func lay_on(material: ShaderMaterial, scale: float) -> void:
	var finish: String = material.get_meta(_KEY, "")
	if finish == "":
		return
	var picture := _picture(finish)
	if finish == STICKERS:
		material.set_shader_parameter("sheet", picture)
		return
	material.set_shader_parameter("grain", picture)
	material.set_shader_parameter("grain_size", 0.25 * scale)
	material.set_shader_parameter("wear", _picture("wear"))
	material.set_shader_parameter("wear_size", 0.5 * scale)


static func _picture(title: String) -> Texture2D:
	# An imported picture of this project.
	# godot-ci: keep none
	return load(_PICTURE % title)
