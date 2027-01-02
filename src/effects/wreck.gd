class_name Wreck
extends Node3D
## One broken robot. Takes over its model, and moves the bones so that each part flies off on its own.

const LASTS := 5.0
const SHRINKS := 0.5 ## At the end.
const HOLDS := 0.25 ## The chance that a part stays on what it hangs on.
const BLAST := 4.5 ## m/s

var _skeleton: Skeleton3D
var _field: GravityField
var _lights: RobotLights
var _parts: Array[LoosePart] = []
var _age := 0.0


func take(robot: Robot) -> void:
	_field = robot.falls_in()
	_skeleton = robot.model.find_children("*", "Skeleton3D", true, false)[0]
	var poses := _last_pose()
	robot.model.reparent(self)
	for modifier in _skeleton.find_children("*", "SkeletonModifier3D", false, false):
		modifier.free()
	for mesh: MeshInstance3D in _skeleton.find_children("*", "MeshInstance3D", false, false):
		mesh.material_overlay = null
	_lights = RobotLights.new(robot.model)
	_break(poses, robot)


func _process(delta: float) -> void:
	_age += delta
	if _age >= LASTS:
		queue_free()
		return
	_lights.shine(exp(-3.0 * _age) * randf_range(0.2, 1.0))
	var space := get_world_3d().direct_space_state
	var back := _skeleton.global_transform.affine_inverse()
	var size := Vector3.ONE * clampf((LASTS - _age) / SHRINKS, 0.01, 1.0)
	for part in _parts:
		part.move(_field.down_at(part.middle()), space, minf(delta, 0.1))
		var shown := part.place.translated(-part.middle()).scaled(size).translated(part.middle())
		_skeleton.set_bone_global_pose(part.bone, back * shown)


## The pose as the modifiers left it. Godot only tells it while they are at work.
func _last_pose() -> Array[Transform3D]:
	var poses: Array[Transform3D] = []
	poses.resize(_skeleton.get_bone_count())
	var modifiers := _skeleton.find_children("*", "SkeletonModifier3D", false, false)
	var note := func() -> void:
		for bone in poses.size():
			poses[bone] = _skeleton.global_transform * _skeleton.get_bone_global_pose(bone)
	note.call()
	(modifiers.back() as SkeletonModifier3D).modification_processed.connect(note)
	_skeleton.modifier_callback_mode_process = Skeleton3D.MODIFIER_CALLBACK_MODE_PROCESS_MANUAL
	_skeleton.advance(0.0)
	_skeleton.notification(Skeleton3D.NOTIFICATION_UPDATE_SKELETON)
	return poses


func _break(poses: Array[Transform3D], robot: Robot) -> void:
	var boxes := PartBoxes.of(_skeleton)
	var into_skeleton := _skeleton.global_transform.affine_inverse()
	var loose: Array[int] = []
	var hangs_on: Array[int] = []
	for bone in poses.size():
		_skeleton.set_bone_global_pose(bone, into_skeleton * poses[bone])
		var parent := _skeleton.get_bone_parent(bone)
		hangs_on.append(bone)
		if parent < 0 or boxes[bone].has_volume() and randf() > HOLDS:
			loose.append(bone)
			continue
		var holder := hangs_on[parent]
		hangs_on[bone] = holder
		if boxes[bone].has_volume():
			boxes[holder] = boxes[holder].merge(poses[holder].affine_inverse() * poses[bone] * boxes[bone])
	var centre := robot.heart.global_position
	for bone in loose:
		var part := LoosePart.new(bone, poses[bone], boxes[bone])
		_throw(part, centre, robot.size, 1.0 if _skeleton.get_bone_parent(bone) >= 0 else 0.25)
		part.add_speed(robot.velocity * 0.6)
		_parts.append(part)


func _throw(part: LoosePart, centre: Vector3, size: float, share: float) -> void:
	var away := centre.direction_to(part.middle()) * randf_range(0.5, 1.2)
	var up := -_field.down_at(centre) * randf_range(0.2, 0.9)
	part.add_speed((away + up) * BLAST * sqrt(size) * share)
	part.spin(Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)) * 5.0 / size)
