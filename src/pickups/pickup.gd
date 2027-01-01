class_name Pickup
extends Area3D
## A cell that heals whoever touches it, unless they are well.

signal taken(pickup: Pickup)

@export var healing := 40.0

@onready var _cell: Node3D = $Model/Cell


func _process(delta: float) -> void:
	_cell.rotate_object_local(Vector3.UP, delta * 1.5)
	_cell.position.y = 0.75 + sin(Time.get_ticks_msec() * 0.003) * 0.06


func _physics_process(_delta: float) -> void:
	for area in get_overlapping_areas():
		var player := area.get_parent() as Player
		if player and not player.health.is_full() and not player.health.is_dead():
			player.health.heal(healing)
			taken.emit(self)
			queue_free()
			return
