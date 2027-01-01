class_name Robot
extends CharacterBody3D
## Any hostile robot: a body that can be destroyed. What it does is up to its mind, a child node.

signal destroyed(robot: Robot)

@export var kind := &"drone" ## Names its sounds.
@export var points := 100
@export var size := 1.0 ## How big a bang it makes.
@export var heart: Node3D ## What to aim at, if not its origin.
@export var title := "" ## Shown above a health bar, for those that matter.

var target: Player
var bolts: Bolts
var awake := false ## Robots do nothing until they have fully appeared.

@onready var health: Health = $Health
@onready var armour: Armour = $Armour


func _ready() -> void:
	if heart == null:
		heart = self
	heart.add_to_group(AimAssist.TARGETS)
	health.died.connect(_on_died)


## Gives the robot what it needs to fight. Call before it enters the tree.
func enlist(against: Player, arsenal: Bolts) -> void:
	target = against
	bolts = arsenal


## Whether the robot can see the player.
func sees_target() -> bool:
	return Sight.is_clear(get_world_3d(), heart.global_position, target.view.global_position)


func _on_died() -> void:
	awake = false
	heart.remove_from_group(AimAssist.TARGETS)
	destroyed.emit(self)
