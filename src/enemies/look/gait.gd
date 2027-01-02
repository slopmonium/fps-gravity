class_name Gait
extends Node3D
## Has a crawler walk: puts every foot on what is really under it, be it a floor, a crate or a tube.
## The legs take turns in two groups, one steps while the other carries. Belongs where the model is.

signal stepped(place: Vector3, limping: bool) ## A foot came down.
signal landed

const SLOWEST := 0.3 ## Seconds for a step, when there is no hurry.
const QUICKEST := 0.085
const HOP := 0.08 ## Seconds without a floor that are not a jump yet.

@export var robot: Robot
@export var gravity: PersonalGravity
@export var legs: TwoBoneIK3D ## In the order in which they sit around the body.
@export var soles: CopyTransformModifier3D ## Lays the feet flat, one setting for each leg. Spikes don't need it.
@export var stride := 0.3 ## How far a foot gets ahead of the place where it belongs, and behind it.
@export var lift := 0.2
@export var reach := 0.5 ## How far above and below that place it finds something to stand on.
@export var rearing: Array[int] = [] ## The legs that it raises before a leap.

var _feet: Array[Foot] = []
var _targets: Array[Marker3D] = []
var _standing := false
var _turn := 0 ## The group that steps next.
var _air_time := INF
var _tucked := 0.0 ## 1 when the legs are drawn in, in the air.
var _rear_time := 0.0
var _rear_left := 0.0


func _ready() -> void:
	var skeleton := legs.get_skeleton()
	for i in legs.setting_count:
		var hip := skeleton.get_bone_global_rest(legs.get_root_bone(i)).origin
		var knee := skeleton.get_bone_global_rest(legs.get_middle_bone(i)).origin
		var foot := skeleton.get_bone_global_rest(legs.get_end_bone(i)).origin
		_feet.append(Foot.new(foot))
		_targets.append(_marker(foot))
		legs.set_target_node(i, legs.get_path_to(_targets[i]))
		if soles:
			soles.set_reference_node(i, soles.get_path_to(_targets[i]))
		legs.set_pole_node(i, legs.get_path_to(_marker(knee + (knee - (hip + foot) * 0.5) * 5.0)))


## Raises the front for this long.
func rear(time: float) -> void:
	_rear_time = time
	_rear_left = time


## One leg is broken from now on.
func limp() -> void:
	(_feet.pick_random() as Foot).lame = true


func _physics_process(delta: float) -> void:
	_air_time = 0.0 if robot.is_on_floor() else _air_time + delta


func _process(delta: float) -> void:
	if not robot.awake:
		return
	var frame := get_global_transform_interpolated().orthonormalized()
	if not _standing:
		_standing = true
		_plant(frame)
	if _air_time > HOP:
		_tucked = lerpf(1.0, _tucked, exp(-9.0 * delta))
	else:
		if _tucked > 0.5:
			_plant(frame)
			_tucked = 0.5
			landed.emit()
		_tucked *= exp(-22.0 * delta)
		_walk(frame, delta)
	_rear_left = maxf(0.0, _rear_left - delta)
	_show(frame)


func _plant(frame: Transform3D) -> void:
	for foot in _feet:
		_aim(foot, frame, Vector3.ZERO)
		foot.arrive()


func _walk(frame: Transform3D, delta: float) -> void:
	var up := frame.basis.y
	var way := robot.velocity.slide(up)
	var time := clampf(1.6 * stride / maxf(way.length(), 0.01), QUICKEST, SLOWEST)
	var ahead := way.limit_length(1.0) * stride * 0.8
	var busy := false
	for foot in _feet:
		if not foot.is_stepping():
			continue
		busy = true
		_aim(foot, frame, ahead)
		if foot.move(up * lift, delta):
			stepped.emit(foot.place, foot.lame)
	if not busy:
		_turn = 0 if _behind(0, frame) > _behind(1, frame) else 1
		# Once it stands, the feet tidy themselves up.
		if _behind(_turn, frame) > stride * (0.6 if way.length() > 0.3 else 0.25):
			for i in range(_turn, _feet.size(), 2):
				_feet[i].step(time)
				_aim(_feet[i], frame, ahead)


## How far the worst foot of a group is from where it belongs.
func _behind(group: int, frame: Transform3D) -> float:
	var most := 0.0
	for i in range(group, _feet.size(), 2):
		most = maxf(most, _feet[i].off(_belongs(_feet[i], frame)))
	return most


## The place of a foot on a flat floor.
func _belongs(foot: Foot, frame: Transform3D) -> Vector3:
	return frame * Vector3(foot.home.x, 0.0, foot.home.z)


func _aim(foot: Foot, frame: Transform3D, ahead: Vector3) -> void:
	var up := frame.basis.y
	var ankle := foot.home.y
	var wanted := _belongs(foot, frame) + ahead
	var above := wanted + up * reach
	# A wall beside it is as good as a floor.
	var hit := _look(frame.origin + up * reach, above)
	if hit.is_empty():
		hit = _look(above, above + gravity.down_at(above) * reach * 2.2)
	if hit.is_empty():
		foot.aim(wanted + up * ankle, up, wanted)
	else:
		foot.aim(hit.position + hit.normal * ankle, hit.normal, wanted)


func _look(from: Vector3, to: Vector3) -> Dictionary:
	var ray := PhysicsRayQueryParameters3D.create(from, to, Layers.SOLID)
	return get_world_3d().direct_space_state.intersect_ray(ray)


func _show(frame: Transform3D) -> void:
	var back := frame.affine_inverse()
	var raised := sin(PI * _rear_left / _rear_time) if _rear_left > 0.0 else 0.0
	for i in _feet.size():
		var foot := _feet[i]
		var place := back * foot.place
		var turn := Quaternion(Vector3.UP, back.basis * foot.normal).slerp(Quaternion.IDENTITY, _tucked)
		var drawn_in := Vector3(foot.home.x * 0.72, foot.home.y + reach * 0.5, foot.home.z * 0.72)
		place = place.lerp(drawn_in, _tucked)
		if i in rearing:
			place = place.lerp(foot.home + Vector3(0, reach * 1.5, -reach * 0.5), raised)
		_targets[i].transform = Transform3D(Basis(turn), place)


func _marker(at: Vector3) -> Marker3D:
	var made := Marker3D.new()
	made.position = at
	made.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(made)
	return made
