class_name Ember
extends EffectPart
## The spot where a shot struck a wall. It glows, cools down and is gone.

@export var spot: MeshInstance3D

var _paint: ShaderMaterial


func _ready() -> void:
	_paint = spot.get_active_material(0).duplicate()
	spot.material_override = _paint


func start() -> void:
	spot.rotation.y = randf() * TAU


func _show_at(moment: float) -> void:
	_paint.set_shader_parameter(&"moment", moment)
