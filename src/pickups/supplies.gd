class_name Supplies
extends Node3D
## Lays out pickups when a wave starts.

signal taken

@export var pickup: PackedScene
@export var per_wave := 3


func lay_out(room: Room) -> void:
	clear()
	var points := room.spawn_points("pickup")
	points.shuffle()
	for point in points.slice(0, per_wave):
		var laid: Pickup = pickup.instantiate()
		add_child(laid)
		laid.global_transform = point.global_transform
		laid.taken.connect(func(_which: Pickup) -> void: taken.emit())


func clear() -> void:
	for child in get_children():
		child.queue_free()
