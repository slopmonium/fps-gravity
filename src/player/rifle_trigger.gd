class_name RifleTrigger
extends Node
## Pulls the rifle's trigger while the player wants to fire.

@export var player: Player
@export var rifle: Rifle


func _physics_process(_delta: float) -> void:
	rifle.trigger = player.intent.firing and not player.health.is_dead()
