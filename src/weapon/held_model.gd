class_name HeldModel
extends Node3D
## A model that the player holds. It is drawn with a narrower view than the world, and in front of walls.

const VIEW := 68.0 ## Degrees from top to bottom.
const NEARNESS := 0.25 ## How close it is drawn, compared to where it is. This keeps it out of walls.
const AT_REST := &"idle"

var _surfaces: Dictionary[String, BaseMaterial3D] = {}

@onready var _moves: AnimationPlayer = find_child("AnimationPlayer", true, false)


func _ready() -> void:
	for node in find_children("*", "MeshInstance3D", true, false):
		_hold(node as MeshInstance3D)
	_moves.animation_finished.connect(func(_which: StringName) -> void: _moves.play(AT_REST, 0.2))


func play(move: StringName) -> void:
	_moves.stop()
	_moves.play(move)


func is_playing(move: StringName) -> bool:
	return _moves.current_animation == move


## One of its materials, by the name that it has in Blender.
func surface(title: String) -> BaseMaterial3D:
	return _surfaces[title]


## The narrower view makes things on it appear further out than they are. This is where that is, in the eyes of the camera.
static func seen_by(camera: Camera3D, point: Vector3) -> Vector3:
	var place := camera.to_local(point)
	var wider := tan(deg_to_rad(camera.fov * 0.5)) / tan(deg_to_rad(VIEW * 0.5))
	return camera.to_global(Vector3(place.x * wider, place.y * wider, place.z))


func _hold(mesh: MeshInstance3D) -> void:
	# Nobody is holding it as far as lamps can see, and a rifle alone casts an odd shadow.
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in mesh.mesh.get_surface_count():
		var material: BaseMaterial3D = mesh.get_active_material(i).duplicate()
		material.use_z_clip_scale = true
		material.z_clip_scale = NEARNESS
		material.use_fov_override = true
		material.fov_override = VIEW
		mesh.set_surface_override_material(i, material)
		_surfaces[material.resource_name] = material
