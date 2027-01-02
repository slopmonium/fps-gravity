class_name Fade
extends RefCounted
## Makes a mesh fade away through its material. Godot's own `transparency` only does that in Forward+.

var _paint: StandardMaterial3D
var _shader: ShaderMaterial
var _full := 1.0


func _init(mesh: MeshInstance3D) -> void:
	var own := mesh.get_active_material(0).duplicate() as Material
	mesh.material_override = own
	_shader = own as ShaderMaterial
	_paint = own as StandardMaterial3D
	if _paint:
		_full = _paint.albedo_color.a


## 1 is as it was made, 0 is gone.
func leave(part: float) -> void:
	if _paint:
		_paint.albedo_color.a = _full * part
	else:
		_shader.set_shader_parameter(&"strength", part)
