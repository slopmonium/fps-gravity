class_name Robot
extends CharacterBody3D
## Any hostile robot: a body that can be destroyed. What it does is up to its mind, a child node.

signal destroyed(robot: Robot)

@export var kind := &"drone" ## Names its sounds.
@export var points := 100
@export var size := 1.0 ## How big a bang it makes.
@export var heart: Node3D ## What to aim at, if not its origin.
@export var title := "" ## Shown above a health bar, for those that matter.
@export var model: Node3D ## What is left of it when it breaks.
@export var gravity: PersonalGravity ## None for those that fly.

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


## Puts it somewhere. Unless it flies, it holds on to what is below it there.
func place(where: Transform3D) -> void:
	global_transform = where
	reset_physics_interpolation()
	if gravity:
		gravity.reset(FlatGravity.new(-where.basis.y))


## Whether the robot can see the player.
func sees_target() -> bool:
	return Sight.is_clear(get_world_3d(), heart.global_position, target.view.global_position)


## The gravity in which its parts fall. What flies has none of its own, so that is the player's.
func falls_in() -> GravityField:
	return gravity.field if gravity else target.gravity.field


func _on_died() -> void:
	awake = false
	heart.remove_from_group(AimAssist.TARGETS)
	destroyed.emit(self)
