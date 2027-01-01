class_name AimAssist
extends Node
## Mild help for thumbs: slows the view down over robots and bends shots that barely miss.

const TARGETS := &"targets" ## The group of all things worth aiming at.

@export var enabled := false
@export var bend_angle := 2.2 ## Degrees off at which a shot still hits.
@export var slow_angle := 5.0
@export var slowest := 0.5 ## Share of the turning speed that is left right on a robot.


## Where a shot goes that was aimed along `way`.
func bend(from: Vector3, way: Vector3) -> Vector3:
	if not enabled:
		return way
	var best := _nearest(from, way, deg_to_rad(bend_angle))
	return from.direction_to(best.global_position) if best else way


## How much of a turn of the view to let through.
func ease_look(from: Vector3, way: Vector3) -> float:
	if not enabled:
		return 1.0
	var widest := deg_to_rad(slow_angle)
	var best := _nearest(from, way, widest)
	if best == null:
		return 1.0
	return lerpf(slowest, 1.0, way.angle_to(from.direction_to(best.global_position)) / widest)


func _nearest(from: Vector3, way: Vector3, widest: float) -> Node3D:
	var best: Node3D = null
	for target: Node3D in get_tree().get_nodes_in_group(TARGETS):
		var angle := way.angle_to(from.direction_to(target.global_position))
		if angle < widest and Sight.is_clear(target.get_world_3d(), from, target.global_position):
			widest = angle
			best = target
	return best
