class_name GravityMarker
extends Node3D
## Shows where gravity would go while the player aims it: a ring on a wall, a band around a cylinder.

const MIN_TURN := deg_to_rad(20.0) ## Nothing to show for a surface that is the floor already.

const SHINE := preload("res://src/player/marker.gdshader")

@export var player: Player

@onready var _flat: Node3D = $Model/Flat
@onready var _band: Node3D = $Model/Band


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var material := ShaderMaterial.new()
	material.shader = SHINE
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = material
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _process(_delta: float) -> void:
	var target := player.aimed_gravity() if player.intent.aiming_gravity else null
	visible = target != null and _would_turn(target)
	if not visible:
		return
	_flat.visible = target.cylinder == null
	_band.visible = not _flat.visible
	if target.cylinder:
		_wrap(target)
	else:
		_lay(target)


func _would_turn(target: GravityTarget) -> bool:
	var at := player.global_position
	return target.field().down_at(at).angle_to(player.gravity.down_at(at)) > MIN_TURN


func _lay(target: GravityTarget) -> void:
	var size := clampf(player.global_position.distance_to(target.point) * 0.14, 0.7, 3.5)
	var ahead := player.view.heading().slide(target.normal)
	if ahead.length_squared() < 0.01:
		ahead = player.view.global_basis.y.slide(target.normal)
	var basis := Basis.looking_at(ahead, target.normal) * Basis(Vector3.UP, Time.get_ticks_msec() * 0.0006)
	_flat.global_transform = Transform3D(basis.scaled(Vector3.ONE * size), target.point + target.normal * 0.04)


func _wrap(target: GravityTarget) -> void:
	var tube := target.cylinder
	var axis := tube.global_basis.y.normalized()
	var middle := tube.global_position + axis * (target.point - tube.global_position).dot(axis)
	var basis := tube.global_basis.orthonormalized() * Basis(Vector3.UP, Time.get_ticks_msec() * 0.0006)
	var wide := tube.radius + 0.12
	_band.global_transform = Transform3D(basis.scaled_local(Vector3(wide, 2.4, wide)), middle)
