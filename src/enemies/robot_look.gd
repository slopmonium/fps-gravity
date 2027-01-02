class_name RobotLook
extends Node3D
## How a robot appears and flashes. Holds its model.

const FLASH := preload("res://src/enemies/flash.tres")
const APPEAR_TIME := 0.9

@export var robot: Robot

var _meshes: Array[MeshInstance3D] = []
var _flash := 0.0


func _ready() -> void:
	for node: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		node.layers |= Mirror.SHINY_LAYER # Dark armour shows the room in it.
		_meshes.append(node)
	_appear()


func flash(time := 0.07) -> void:
	_flash = maxf(_flash, time)
	_cover(FLASH)


func _process(delta: float) -> void:
	if _flash > 0.0:
		_flash -= delta
		if _flash <= 0.0:
			_cover(null)


func _cover(material: Material) -> void:
	for mesh in _meshes:
		mesh.material_overlay = material


func _appear() -> void:
	var full := scale
	scale = full * 0.05
	flash(APPEAR_TIME)
	var tween := create_tween()
	tween.tween_property(self, "scale", full, APPEAR_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func() -> void: robot.awake = not robot.health.is_dead())
