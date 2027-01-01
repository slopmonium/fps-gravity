class_name Hit
extends RefCounted
## One blow: how hard, where and from which way.

var damage: float
var point: Vector3
var direction: Vector3


func _init(how_hard: float, at: Vector3, along: Vector3) -> void:
	damage = how_hard
	point = at
	direction = along
