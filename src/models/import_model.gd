@tool
extends EditorScenePostImport
## Gives a model the same kind of materials as the station. Those without a finish, such as lights, stay as they are.

const SURFACE := preload("res://src/station/shaders/lit_surface.gdshader")
const STICKER := preload("res://src/station/shaders/lit_sticker.gdshader")

var _made: Dictionary[Material, Material] = {}


func _post_import(scene: Node) -> Object:
	var skin := ModelSkin.new()
	skin.name = "Skin"
	var skinned: Array[MeshInstance3D] = []
	for node: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
		node.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC # Models take the light of the room that they are in.
		if node.skin:
			skinned.append(node)
		for i in node.mesh.get_surface_count():
			var source := node.mesh.surface_get_material(i) as BaseMaterial3D
			if not _made.has(source):
				_made[source] = _material(source, skin)
			node.mesh.surface_set_material(i, _made[source])
	if skinned:
		PartBoxes.measure(skinned[0].get_node(skinned[0].skeleton), skinned)
	scene.add_child(skin)
	skin.owner = scene
	return scene


func _material(source: BaseMaterial3D, skin: ModelSkin) -> Material:
	source.vertex_color_use_as_albedo = false # They tell where edges are.
	var finish := Finish.wanted_by(source)
	if finish == "":
		return source
	var material := ShaderMaterial.new()
	material.shader = STICKER if finish == Finish.STICKERS else SURFACE
	SurfaceLibrary.take_over(material, source)
	skin.surfaces.append(material)
	return material
