class_name WarmUp
extends Node3D
## Draws things once, tiny, while the title shows. The graphics card then knows them before the
## fight begins, where preparing them would make the game stutter.

const TIME := 0.5
const TINY := 0.02

@export var things: Array[PackedScene] = []
@export var effects: Effects
@export var camera: Camera3D


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	global_transform = camera.global_transform.translated_local(Vector3.FORWARD * 2.0)
	for scene in things:
		var thing: Node3D = scene.instantiate()
		thing.scale = Vector3.ONE * TINY
		add_child(thing)
	effects.warm_up.call_deferred(global_position)
	get_tree().create_timer(TIME).timeout.connect(queue_free)
