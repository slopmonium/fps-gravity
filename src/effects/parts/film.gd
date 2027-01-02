class_name Film
extends EffectPart
## Plays a picture with many frames on a sheet that faces the camera, a little differently each time.

const TILT := 0.45 ## The most that it leans to a side, in radians. The light on the smoke should still come from above.

@export var sheet: MeshInstance3D

var _paint: ShaderMaterial


func _ready() -> void:
	_paint = sheet.get_active_material(0).duplicate()
	sheet.material_override = _paint


func start() -> void:
	_paint.set_shader_parameter(&"tilt", randf_range(-TILT, TILT))
	_paint.set_shader_parameter(&"side", 1.0 if randf() < 0.5 else -1.0)


func _show_at(moment: float) -> void:
	_paint.set_shader_parameter(&"moment", moment)
