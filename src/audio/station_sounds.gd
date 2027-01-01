class_name StationSounds
extends Node
## What is heard of robots, doors, pickups and waves.

@export var speakers: Speakers
@export var battle: Battle
@export var run: Run
@export var station: Station
@export var supplies: Supplies


func _ready() -> void:
	battle.robot_appeared.connect(_listen_to)
	battle.robot_destroyed.connect(func(robot: Robot) -> void:
		speakers.play_at(&"slam" if robot.size > 2.0 else &"explosion", robot.global_position))
	battle.wave_started.connect(func(_number: int, _total: int) -> void: speakers.play(&"wave"))
	run.room_cleared.connect(func(_index: int) -> void: speakers.play(&"clear"))
	supplies.taken.connect(speakers.play.bind(&"heal"))
	for door in station.doors:
		door.moved.connect(func(opening: bool) -> void:
			speakers.play_at(&"door_open" if opening else &"door_close", door.global_position))


func _listen_to(robot: Robot) -> void:
	speakers.play_at(&"appear", robot.global_position)
	var at_robot := func(what: StringName) -> void: speakers.play_at(what, robot.global_position)
	for part in robot.find_children("*", "Node", true, false):
		if part is Gunner:
			part.fired.connect(func(muzzle: Node3D) -> void:
				speakers.play_at(robot.kind + "_fire", muzzle.global_position))
			part.aiming.connect(func(_time: float) -> void: at_robot.call(&"aiming"))
		elif part is CrawlerMind:
			part.leaping.connect(func(_time: float) -> void: at_robot.call(&"leap"))
			part.bit.connect(at_robot.bind(&"bite"))
		elif part is Slam:
			part.slammed.connect(at_robot.bind(&"slam"))
