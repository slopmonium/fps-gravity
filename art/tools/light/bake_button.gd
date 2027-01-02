extends RefCounted
## Presses the editor's "Bake Lightmaps" button, which is the only way in for scripts.

var _tree: SceneTree
var _plugin: Node


func _init(tree: SceneTree) -> void:
	_tree = tree
	_plugin = tree.root.find_children("*", "LightmapGIEditorPlugin", true, false)[0]


## Returns once the bake is done.
func press(scene: Node, gi: LightmapGI) -> void:
	_tree.edited_scene_root = scene
	EditorInterface.edit_node(gi)
	await _tree.process_frame
	_plugin.call("_bake")
	_tree.edited_scene_root = null
