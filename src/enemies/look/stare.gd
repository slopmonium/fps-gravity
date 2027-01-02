class_name Stare
extends LookAtModifier3D
## Keeps a robot's head turned to the player.

@export var robot: Robot


func _ready() -> void:
	if robot.target:
		target_node = get_path_to(robot.target.view)
