class_name Armour
extends Node
## Leads every blow on a body's hurtboxes to its shield, if it has one, and then to its health.

signal struck(hit: Hit)

@export var health: Health
@export var shield: Shield
@export var boxes: Array[Hurtbox] = []


func _ready() -> void:
	for box in boxes:
		box.struck.connect(_take)


func _take(hit: Hit) -> void:
	if health.is_dead():
		return
	health.lose(shield.absorb(hit.damage) if shield else hit.damage)
	struck.emit(hit)
