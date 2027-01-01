class_name FightEffects
extends Node3D
## Adds to what the game shows of a fight anyway: sparks that bounce, smoke, burnt marks, and light from it all.

const FLOOR_BELOW := 3.5 ## A robot that blows up this close to a wall leaves a mark there.

var stage: Stage
var battle: Battle

@onready var _hits: EffectPool = $Hits
@onready var _bursts: EffectPool = $Bursts
@onready var _blasts: EffectPool = $Blasts
@onready var _marks: EffectPool = $Marks
@onready var _hostile_marks: EffectPool = $HostileMarks
@onready var _blast_marks: EffectPool = $BlastMarks


func _ready() -> void:
	($BoltLights as BoltLights).bolts = stage.bolts
	stage.rifle.fired.connect(_on_fired)
	stage.bolts.burst.connect(_on_burst)
	battle.robot_destroyed.connect(_on_destroyed)
	_warm_up.call_deferred()


## Plays everything once, tiny, while the curtain is closed. The graphics card then knows it before the fight.
func _warm_up() -> void:
	var eye := get_viewport().get_camera_3d().global_transform
	for pool in find_children("*", "EffectPool", false, false):
		(pool as EffectPool).play_on(eye.translated_local(Vector3.FORWARD * 2.0).origin, Vector3.UP, 0.02)


func _on_fired(end: Vector3, normal: Vector3, struck: Hurtbox) -> void:
	if normal == Vector3.ZERO:
		return
	_hits.play_on(end + normal * 0.02, normal)
	if not struck:
		_marks.play_on(end, normal)


func _on_burst(point: Vector3, normal: Vector3, struck: Hurtbox) -> void:
	if struck or normal == Vector3.ZERO:
		return
	_bursts.play_on(point + normal * 0.02, normal)
	_hostile_marks.play_on(point, normal)


func _on_destroyed(robot: Robot) -> void:
	var at := robot.heart.global_position
	var down := -robot.global_basis.y.normalized()
	_blasts.play_on(at, -down, robot.size)
	var ray := PhysicsRayQueryParameters3D.create(at, at + down * FLOOR_BELOW * robot.size, Layers.GRAVITY)
	var hit := get_world_3d().direct_space_state.intersect_ray(ray)
	if hit:
		_blast_marks.play_on(hit.position, hit.normal, robot.size)
