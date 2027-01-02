class_name Wreckage
extends Node3D
## Leaves the parts of broken robots lying around for a while.

const MOST := 5 ## Older ones go first, as they all take time to draw.


func leave(robot: Robot) -> void:
	var wreck := Wreck.new()
	add_child(wreck)
	wreck.take(robot)
	if get_child_count() > MOST:
		get_child(0).queue_free()


func clear() -> void:
	for wreck in get_children():
		wreck.queue_free()
