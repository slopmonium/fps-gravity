@tool
extends EditorScenePostImport
## Turns an imported room into the game's nodes. The kinds were set by art/tools/export_room.py.

const LAYERS: Dictionary[String, int] = {
	"Structure": Layers.STRUCTURE,
	"Glass": Layers.STRUCTURE,
	"Props": Layers.PROPS,
}


func _post_import(scene: Node) -> Object:
	var room := Room.new()
	room.name = scene.name
	var parts: Dictionary[String, Array] = {}
	_collect(scene, parts)
	_add_looks(room, parts)
	_add_light(room)
	_add_mirror(room)
	for kind in LAYERS:
		_add_solids(room, kind, parts.get(kind, []))
	for node: Node3D in parts.get("Cylinders", []):
		_add_cylinder(room, node)
	for node: Node3D in parts.get("Spawns", []):
		_add_spawn(room, node)
	scene.free()
	return room


func _collect(node: Node, parts: Dictionary[String, Array]) -> void:
	var extras: Dictionary = node.get_meta("extras", {})
	if extras.has("kind"):
		parts.get_or_add(extras.kind, []).append(node)
	for child in node.get_children():
		_collect(child, parts)


func _add_looks(room: Room, parts: Dictionary[String, Array]) -> void:
	var source: MeshInstance3D = parts["Room"][0]
	var extras: Dictionary = source.get_meta("extras")
	room.low = _vector(extras.low)
	room.high = _vector(extras.high)
	room.clear_spot = _vector(extras.reflect_from)
	var library := SurfaceLibrary.new(room.low, room.high, room.clear_spot)
	library.dress(source.mesh)
	_add_mesh(room, "Looks", source)
	for kind: String in ["Stickers", "Glass"]:
		for node: MeshInstance3D in parts.get(kind, []):
			library.dress(node.mesh)
			_add_mesh(room, kind, node)
			if kind == "Glass":
				(room.get_child(-1) as MeshInstance3D).layers |= Mirror.SHINY_LAYER
	var skin := RoomSkin.new()
	skin.name = "Skin"
	skin.pictures = get_source_file().get_basename()
	skin.surfaces = library.surfaces
	_add(room, skin, room)


func _add_light(room: Room) -> void:
	var light := RoomLight.new()
	light.name = "Light"
	light.files = get_source_file().get_basename()
	_add(room, light, room)


func _add_mirror(room: Room) -> void:
	var mirror := Mirror.for_room(room)
	mirror.name = "Mirror"
	_add(room, mirror, room)


func _vector(text: String) -> Vector3:
	var numbers: Array = JSON.parse_string(text)
	return Vector3(numbers[0], numbers[1], numbers[2])


func _add_mesh(room: Room, title: String, source: MeshInstance3D) -> void:
	var looks := MeshInstance3D.new()
	looks.name = title
	looks.mesh = source.mesh
	looks.layers = Room.LOOKS_LAYER
	looks.transform = source.transform
	looks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_add(room, looks, room)


func _add_solids(room: Room, kind: String, nodes: Array) -> void:
	if nodes.is_empty():
		return
	var body := StaticBody3D.new()
	body.name = kind + "Body"
	body.collision_layer = LAYERS[kind]
	body.collision_mask = 0
	_add(room, body, room)
	for node: MeshInstance3D in nodes:
		var shape := CollisionShape3D.new()
		# Props are convex, which is quicker. What one stands on has to be exact.
		shape.shape = node.mesh.create_convex_shape() if kind == "Props" else node.mesh.create_trimesh_shape()
		shape.transform = node.transform
		_add(body, shape, room)


func _add_cylinder(room: Room, node: Node3D) -> void:
	var extras: Dictionary = node.get_meta("extras")
	var body := GravityCylinder.new()
	body.name = node.name
	body.transform = node.transform
	body.radius = extras.radius
	body.length = extras.length
	body.collision_layer = Layers.CYLINDERS
	body.collision_mask = 0
	_add(room, body, room)
	var shape := CollisionShape3D.new()
	var form := CylinderShape3D.new()
	form.radius = body.radius
	form.height = body.length
	shape.shape = form
	_add(body, shape, room)


func _add_spawn(room: Room, node: Node3D) -> void:
	var point := SpawnPoint.new()
	point.what = node.get_meta("extras").what
	point.name = node.name
	point.transform = node.transform
	_add(room, point, room)


func _add(parent: Node, child: Node, owner: Node) -> void:
	parent.add_child(child, true)
	child.owner = owner
