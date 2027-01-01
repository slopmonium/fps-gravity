class_name Slam
extends Node
## Landing after a leap shakes the floor and hurts whoever stands near.

signal slammed

@export var robot: Robot
@export var radius := 6.0
@export var damage := 25.0
@export var push := 11.0

var _in_air := 0.0


func _physics_process(delta: float) -> void:
	if not robot.is_on_floor():
		_in_air += delta
	elif _in_air > 0.0:
		if _in_air > 0.5 and robot.awake:
			_land()
		_in_air = 0.0


func _land() -> void:
	slammed.emit()
	var player := robot.target
	var way := player.global_position - robot.global_position
	if way.length() < radius and not player.is_airborne():
		player.armour.boxes[0].strike(Hit.new(damage, player.global_position, way.normalized()))
		player.velocity += way.normalized() * push + robot.up_direction * push * 0.5
