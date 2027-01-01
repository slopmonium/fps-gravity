class_name Door
extends Node3D
## Two leaves that slide apart for the player, unless locked.

signal moved(opening: bool)

const LOCKED := Color(1.0, 0.18, 0.3)
const FREE := Color(0.25, 0.95, 0.6)
const WIDTH := 2.05 ## How far each leaf slides.

@export var near := 6.0 ## It opens for a player who is closer than this.
@export var speed := 7.0

var visitor: Node3D ## Whom it opens for.
var locked := true:
	set(value):
		locked = value
		_show_state()

var _open := 0.0 ## From 0, closed, to `WIDTH`.
var _opening := false
var _light: StandardMaterial3D

@onready var _leaves: Array[Node3D] = [$Left, $Right]


func _ready() -> void:
	for node in find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		for i in mesh.mesh.get_surface_count():
			var material := mesh.mesh.surface_get_material(i)
			if material.resource_name == "status":
				if _light == null:
					_light = material.duplicate()
				mesh.set_surface_override_material(i, _light)
	_show_state()


func is_closed() -> bool:
	return _open <= 0.0


func _physics_process(delta: float) -> void:
	var wanted := not locked and visitor != null and global_position.distance_to(visitor.global_position) < near
	if wanted != _opening:
		_opening = wanted
		moved.emit(_opening)
	_open = move_toward(_open, WIDTH if _opening else 0.0, speed * delta)
	_leaves[0].position.x = -_open
	_leaves[1].position.x = _open


func _show_state() -> void:
	if _light:
		_light.emission = LOCKED if locked else FREE
		_light.albedo_color = _light.emission
