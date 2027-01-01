class_name Rifle
extends Node
## The energy rifle: when it fires and what it hits. How it looks and sounds is up to others.

signal fired(end: Vector3, normal: Vector3, struck: Hurtbox) ## `normal` is zero if nothing was hit.

const REACH := 200.0

@export var eye: Node3D ## Shots go where this looks.
@export var aim_assist: AimAssist
@export var damage := 10.0
@export var shots_per_second := 9.0
@export var spread := 0.35 ## Degrees, once it is hot.

var trigger := false

var _wait := 0.0

@onready var heat: HeatGauge = $Heat


func _physics_process(delta: float) -> void:
	_wait = maxf(0.0, _wait - delta)
	if trigger and _wait <= 0.0 and not heat.is_locked():
		_wait = 1.0 / shots_per_second
		_shoot()
		heat.add_shot()


func _shoot() -> void:
	var from := eye.global_position
	var way := aim_assist.bend(from, -eye.global_basis.z)
	way = _scatter(way)
	var ray := PhysicsRayQueryParameters3D.create(from, from + way * REACH, Layers.SOLID | Layers.ENEMIES)
	ray.collide_with_areas = true
	var hit := eye.get_world_3d().direct_space_state.intersect_ray(ray)
	if hit.is_empty():
		fired.emit(from + way * REACH, Vector3.ZERO, null)
		return
	var struck := hit.collider as Hurtbox
	if struck:
		struck.strike(Hit.new(damage, hit.position, way))
	fired.emit(hit.position, hit.normal, struck)


func _scatter(way: Vector3) -> Vector3:
	var angle := deg_to_rad(spread) * heat.heat * sqrt(randf())
	var side := way.cross(Vector3.UP if absf(way.y) < 0.9 else Vector3.RIGHT).normalized()
	return way.rotated(side, angle).rotated(way, randf() * TAU)
