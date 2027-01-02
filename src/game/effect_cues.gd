class_name EffectCues
extends Node
## Listens to the fight and has the effects shown for it.

@export var stage: Stage
@export var battle: Battle


func _ready() -> void:
	stage.rifle.fired.connect(_on_fired)
	stage.bolts.burst.connect(_on_bolt_burst)
	battle.robot_destroyed.connect(_on_destroyed)


func _on_fired(end: Vector3, normal: Vector3, struck: Hurtbox) -> void:
	stage.effects.tracer(stage.hands.muzzle(), end)
	if struck:
		stage.effects.robot_hit(end, normal, struck.is_weak_spot())
	elif normal != Vector3.ZERO:
		stage.effects.wall_hit(end, normal)


## Sparks on the player would only fill the screen. The heads-up display shows those hits.
func _on_bolt_burst(point: Vector3, normal: Vector3, struck: Hurtbox) -> void:
	if not struck and normal != Vector3.ZERO:
		stage.effects.bolt_hit(point, normal)


func _on_destroyed(robot: Robot) -> void:
	stage.effects.explosion(robot.heart.global_position, robot.global_basis.y.normalized(), robot.size)
	stage.wreckage.leave(robot)
	var near := 1.0 - robot.global_position.distance_to(stage.player.global_position) / 20.0
	stage.camera.shake(clampf(near, 0.0, 1.0) * robot.size * 0.3)
