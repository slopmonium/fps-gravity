class_name TurretMind
extends Node
## Stays where it is and turns its head after the player.

@export var robot: Robot
@export var yaw: Node3D
@export var pitch: Node3D
@export var turn_speed := 2.2 ## rad/s


func _physics_process(delta: float) -> void:
	if not robot.awake:
		return
	var way := robot.global_basis.inverse() * pitch.global_position.direction_to(robot.target.global_position)
	var flat := Vector2(way.x, way.z).length()
	yaw.rotation.y = rotate_toward(yaw.rotation.y, atan2(-way.x, -way.z), turn_speed * delta)
	pitch.rotation.x = clampf(
			rotate_toward(pitch.rotation.x, atan2(way.y, flat), turn_speed * delta), -0.35, 1.45)
