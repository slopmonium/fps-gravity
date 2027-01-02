class_name StationLight
extends Node3D
## Lights the station with its real lamps, or with the light that was baked in Blender.

const HEADLIGHT := 0.35 ## How much of the light from the player's eyes is left. It keeps robots easy to see.
const MIRRORED := 1.7 ## How much brighter mirrors show things by lamps. Their pictures lack bounced light.
const LIT: Dictionary[Shader, Shader] = { ## From the shaders for baked light to those for lamps.
	preload("res://src/station/shaders/surface.gdshader"): preload("res://src/station/shaders/lit_surface.gdshader"),
	preload("res://src/station/shaders/sticker.gdshader"): preload("res://src/station/shaders/lit_sticker.gdshader"),
}

@export var look: Environment ## What the air and the sky do while the lamps are on.

var stage: Stage

var _baked_look: Environment
var _by_lamps := false

@onready var lamps: StationLamps = $Lamps
@onready var haze: Haze = $Haze


func _ready() -> void:
	_baked_look = stage.world.environment
	lamps.put_into(stage.station)
	haze.put_into(stage.station)
	stage.station_view.changed.connect(lamps.light_only)
	visible = false


func use_lamps(yes: bool) -> void:
	if yes == _by_lamps:
		return
	_by_lamps = yes
	visible = yes
	for room: Room in stage.station.rooms + stage.station.corridors:
		_dress(room)
		room.mirror.intensity = MIRRORED if yes else 1.0
		room.mirror.look_again(yes)
	for headlight: DirectionalLight3D in get_tree().get_nodes_in_group(&"headlights"):
		headlight.light_energy *= HEADLIGHT if yes else 1.0 / HEADLIGHT
	stage.station_view.keeps_all = yes
	stage.world.environment = look if yes else _baked_look


func _dress(room: Room) -> void:
	for node in room.find_children("*", "MeshInstance3D", false, false):
		var mesh := node as MeshInstance3D
		for i in mesh.mesh.get_surface_count():
			var material := mesh.mesh.surface_get_material(i) as ShaderMaterial
			material.shader = _shader_like(material.shader)
		# Walls have only an inside, but the sun shines on them from outside.
		var casts := _by_lamps and mesh.name == "Looks"
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if casts \
				else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _shader_like(shader: Shader) -> Shader:
	if _by_lamps:
		return LIT.get(shader, shader)
	var baked: Variant = LIT.find_key(shader)
	return baked if baked else shader
