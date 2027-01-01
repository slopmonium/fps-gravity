class_name RobotFactory
extends Node3D
## Makes robots, ready to fight the player, and takes the broken ones away. They become its children.

@export var kinds: Dictionary[StringName, PackedScene] = {}
@export var player: Player
@export var bolts: Bolts
@export var effects: Effects


func make(kind: StringName, where: Transform3D) -> Robot:
	var robot: Robot = kinds[kind].instantiate()
	robot.enlist(player, bolts)
	add_child(robot)
	robot.global_transform = where
	robot.reset_physics_interpolation()
	robot.destroyed.connect(func(gone: Robot) -> void: gone.queue_free())
	effects.appearance(where)
	return robot


func clear() -> void:
	for child in get_children():
		child.queue_free()
