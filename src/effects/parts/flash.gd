class_name Flash
extends EffectPart
## A short light that grows and fades.

@export var light: MeshInstance3D
@export var growth := Vector2(0.3, 1.0) ## Its size at the start and at the end.

@onready var _fade := Fade.new(light)


func start() -> void:
	(light.material_override as ShaderMaterial).set_shader_parameter(&"turn", randf() * TAU)


func _show_at(moment: float) -> void:
	var left := 1.0 - moment
	light.scale = Vector3.ONE * lerpf(growth.x, growth.y, 1.0 - left * left * left)
	_fade.leave(left)
