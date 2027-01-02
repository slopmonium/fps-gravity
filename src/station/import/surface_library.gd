@tool
class_name SurfaceLibrary
extends RefCounted
## Makes the game's materials from those in Blender. Colours and finishes come from Blender, the rest from the name:
## "wall..." and "floor..." get panels, "glass..." can be seen through, all others are plain.

const SURFACE := preload("res://src/station/shaders/surface.gdshader")
const STICKER := preload("res://src/station/shaders/sticker.gdshader")
const GLASS := preload("res://src/station/shaders/glass.gdshader")

## All opaque materials that were made.
var surfaces: Array[ShaderMaterial] = []

var _low: Vector3
var _high: Vector3
var _reflect_from: Vector3
var _accent := Color.WHITE
var _made: Dictionary[String, Material] = {}


func _init(low: Vector3, high: Vector3, reflect_from: Vector3) -> void:
	_low = low
	_high = high
	_reflect_from = reflect_from


## Dresses a mesh in the game's materials.
func dress(mesh: Mesh) -> void:
	for i in mesh.get_surface_count():
		var source := mesh.surface_get_material(i) as BaseMaterial3D
		if source and source.resource_name == "accent2":
			_accent = source.albedo_color
	for i in mesh.get_surface_count():
		mesh.surface_set_material(i, _material(mesh.surface_get_material(i) as BaseMaterial3D))


## Gives a material the looks that one from Blender has.
static func take_over(material: ShaderMaterial, source: BaseMaterial3D) -> void:
	material.resource_name = source.resource_name
	material.set_shader_parameter("colour", source.albedo_color)
	material.set_shader_parameter("roughness", source.roughness)
	material.set_shader_parameter("reflectivity", lerpf(0.05, 0.6, source.metallic))
	if source.emission_enabled:
		material.set_shader_parameter("glow", source.emission)
		material.set_shader_parameter("glow_strength", source.emission_energy_multiplier)
	Finish.choose(material, Finish.wanted_by(source))


func _material(source: BaseMaterial3D) -> Material:
	var title := source.resource_name if source else ""
	if not _made.has(title):
		_made[title] = _glass(source) if title.begins_with("glass") else _surface(source)
	return _made[title]


func _glass(source: BaseMaterial3D) -> Material:
	var material := ShaderMaterial.new()
	material.shader = GLASS
	material.set_shader_parameter("tint", source.albedo_color)
	return material


func _surface(source: BaseMaterial3D) -> Material:
	var material := ShaderMaterial.new()
	material.shader = STICKER if Finish.wanted_by(source) == Finish.STICKERS else SURFACE
	surfaces.append(material)
	material.set_shader_parameter("room_low", _low)
	material.set_shader_parameter("room_high", _high)
	material.set_shader_parameter("reflect_from", _reflect_from)
	material.set_shader_parameter("accent", _accent)
	if source == null:
		return material
	take_over(material, source)
	material.set_shader_parameter("tiled", RoomSkin.tile_of(material) != "")
	return material
