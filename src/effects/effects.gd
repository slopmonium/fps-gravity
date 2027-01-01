class_name Effects
extends Node3D
## All effects that do not belong to one thing. Others say what happened, this shows it.

@onready var _sparks: EffectPool = $Sparks
@onready var _hostile_sparks: EffectPool = $HostileSparks
@onready var _explosions: EffectPool = $Explosions
@onready var _tracers: EffectPool = $Tracers
@onready var _appearances: EffectPool = $Appearances


func shot(from: Vector3, to: Vector3, normal: Vector3) -> void:
	if from.distance_squared_to(to) < 0.01:
		return
	var way := from.direction_to(to)
	var up := Vector3.UP if absf(way.y) < 0.95 else Vector3.RIGHT
	(_tracers.play(Transform3D(Basis.looking_at(way, up), from)) as Tracer).span(from, to)
	if normal != Vector3.ZERO:
		_sparks.play_on(to + normal * 0.02, normal)


func bolt_burst(point: Vector3, normal: Vector3) -> void:
	_hostile_sparks.play_on(point + normal * 0.02, normal if normal != Vector3.ZERO else Vector3.UP)


func explosion(at: Vector3, size: float) -> void:
	_explosions.play_on(at, Vector3.UP, size)


func appearance(where: Transform3D) -> void:
	_appearances.play(where)


## Plays everything once, so that the graphics card has all shaders before the fight.
func warm_up(at: Vector3) -> void:
	shot(at, at + Vector3.FORWARD, Vector3.UP)
	bolt_burst(at, Vector3.UP)
	explosion(at, 0.2)
	appearance(Transform3D(Basis.IDENTITY, at))
