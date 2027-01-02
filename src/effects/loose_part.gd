class_name LoosePart
extends RefCounted
## A part of something that broke: flies, falls, bounces and comes to rest on its flat side.

const BOUNCE := 0.35
const GRIP := 0.55 ## How much speed along the floor is left after touching it.

var place: Transform3D ## Of its bone, in the world.
var bone: int

var _speed: Vector3
var _spin: Vector3
var _middle: Vector3 ## As seen from the bone.
var _half: Vector3
var _flat: int ## The axis along which it is thinnest.
var _resting := false


func _init(of_bone: int, at: Transform3D, box: AABB) -> void:
	bone = of_bone
	place = at
	_middle = box.get_center()
	_half = box.size * 0.5
	_flat = _half.min_axis_index()


func middle() -> Vector3:
	return place * _middle


func add_speed(speed: Vector3) -> void:
	_speed += speed


## Around an axis, by its length in each second.
func spin(turn: Vector3) -> void:
	_spin = turn


func move(down: Vector3, space: PhysicsDirectSpaceState3D, delta: float) -> void:
	if _resting:
		return
	var from := middle()
	var fall := down * PersonalGravity.STRENGTH
	var to := from + _speed * delta + fall * 0.5 * delta * delta
	_speed += fall * delta
	var radius := maxf(_half[_flat], 0.02)
	var way := from.direction_to(to)
	var ray := PhysicsRayQueryParameters3D.create(from, to + way * radius, Layers.SOLID)
	var hit := space.intersect_ray(ray)
	var turned := place.basis
	if _spin.length_squared() > 1e-6:
		turned = Basis(_spin.normalized(), _spin.length() * delta) * turned
	if hit:
		to = hit.position - way * minf(radius, from.distance_to(hit.position)) + hit.normal * 0.005
		_touch(hit.normal)
		turned = _lay_flat(turned, hit.normal, delta)
	place = Transform3D(turned, to - turned * _middle)


func _touch(normal: Vector3) -> void:
	var into := normal * _speed.dot(normal)
	_speed = (_speed - into) * GRIP - into * BOUNCE
	_spin *= 0.6
	_resting = _speed.length_squared() < 0.2


## Parts tip over onto their flat side while they touch something.
func _lay_flat(turned: Basis, normal: Vector3, delta: float) -> Basis:
	var thin := turned[_flat].normalized()
	if thin.dot(normal) < 0.0:
		thin = -thin
	var turn := Quaternion(thin, normal)
	return Basis(Quaternion.IDENTITY.slerp(turn, 1.0 if _resting else 1.0 - exp(-25.0 * delta))) * turned
