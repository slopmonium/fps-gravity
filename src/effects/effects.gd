class_name Effects
extends Node3D
## All effects that do not belong to one thing. Others say what happened, this shows it.

const ABOVE := 0.02 ## How far from the surface hits are shown, so that it does not hide parts of them.
const TINY := 0.02
const BIG := 2.0 ## Robots of this size break apart in several explosions.

@onready var _wall_hits: EffectPool = $WallHits
@onready var _armour_hits: EffectPool = $ArmourHits
@onready var _weak_spot_hits: EffectPool = $WeakSpotHits
@onready var _bolt_hits: EffectPool = $BoltHits
@onready var _explosions: EffectPool = $Explosions
@onready var _big_explosions: EffectPool = $BigExplosions
@onready var _tracers: EffectPool = $Tracers
@onready var _appearances: EffectPool = $Appearances


func tracer(from: Vector3, to: Vector3) -> void:
	if from.distance_squared_to(to) < 0.01:
		return
	var way := from.direction_to(to)
	var up := Vector3.UP if absf(way.y) < 0.95 else Vector3.RIGHT
	(_tracers.play(Transform3D(Basis.looking_at(way, up), from)) as Tracer).span(from, to)


func wall_hit(point: Vector3, normal: Vector3) -> void:
	_wall_hits.play_on(point + normal * ABOVE, normal)


func robot_hit(point: Vector3, normal: Vector3, weak: bool) -> void:
	(_weak_spot_hits if weak else _armour_hits).play_on(point + normal * ABOVE, normal)


func bolt_hit(point: Vector3, normal: Vector3) -> void:
	_bolt_hits.play_on(point + normal * ABOVE, normal)


## Smoke rises along `up`.
func explosion(at: Vector3, up: Vector3, size: float) -> void:
	(_explosions if size < BIG else _big_explosions).play_on(at, up, size)


func appearance(where: Transform3D) -> void:
	_appearances.play(where)


## Plays everything once, tiny, so that the graphics card has all shaders before the fight.
func warm_up(at: Vector3) -> void:
	tracer(at, at + Vector3.FORWARD)
	for pool: EffectPool in find_children("*", "EffectPool", false, false):
		if pool != _tracers:
			pool.play_on(at, Vector3.UP, TINY)
