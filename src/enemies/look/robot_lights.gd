class_name RobotLights
extends RefCounted
## All that glows on one robot. The robots share their materials, so it gets its own.

var _plain: Dictionary[BaseMaterial3D, float] = {}
var _painted: Dictionary[ShaderMaterial, float] = {}


func _init(model: Node3D) -> void:
	for mesh: MeshInstance3D in model.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.get_surface_override_material_count():
			var own := _own(mesh.get_active_material(i))
			if own:
				mesh.set_surface_override_material(i, own)
		# Whoever takes over the model starts with the shared ones again. Nor may a mesh be freed with its own on.
		mesh.tree_exiting.connect(func() -> void:
			for i in mesh.get_surface_override_material_count():
				mesh.set_surface_override_material(i, null), CONNECT_ONE_SHOT)


## 1 is as bright as they were made.
func shine(strength: float) -> void:
	for light in _plain:
		light.emission_energy_multiplier = _plain[light] * strength
	for light in _painted:
		light.set_shader_parameter(&"glow_strength", _painted[light] * strength)


func _own(material: Material) -> Material:
	if material is BaseMaterial3D and material.emission_enabled:
		var plain: BaseMaterial3D = material.duplicate()
		_plain[plain] = plain.emission_energy_multiplier
		return plain
	if material is ShaderMaterial and material.get_shader_parameter(&"glow_strength"):
		var painted: ShaderMaterial = material.duplicate()
		_painted[painted] = painted.get_shader_parameter(&"glow_strength")
		return painted
	return null
