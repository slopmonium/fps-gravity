class_name Bolts
extends MultiMeshInstance3D
## All bolts of energy that fly through the station. They are drawn together, which keeps hundreds cheap.

signal burst(point: Vector3, normal: Vector3, struck: Hurtbox)

const LIFE := 6.0
const LENGTH := 1.3

class Bolt:
	var place: Vector3
	var velocity: Vector3
	var damage: float
	var left: float = LIFE

var _bolts: Array[Bolt] = []


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	multimesh.visible_instance_count = 0


func fire(from: Vector3, velocity: Vector3, damage: float) -> void:
	if _bolts.size() >= multimesh.instance_count:
		return
	var bolt := Bolt.new()
	bolt.place = from
	bolt.velocity = velocity
	bolt.damage = damage
	_bolts.append(bolt)


func clear() -> void:
	_bolts.clear()


func count() -> int:
	return _bolts.size()


## Where the heads of all bolts are.
func places() -> Array[Vector3]:
	var heads: Array[Vector3] = []
	heads.assign(_bolts.map(func(bolt: Bolt) -> Vector3: return bolt.place))
	return heads


func _physics_process(delta: float) -> void:
	var space := get_world_3d().direct_space_state
	var flying: Array[Bolt] = []
	for bolt in _bolts:
		bolt.left -= delta
		if bolt.left > 0.0 and not _meets_something(space, bolt, delta):
			flying.append(bolt)
	_bolts = flying


func _process(_delta: float) -> void:
	# Physics runs in steps. In between, bolts are drawn a little further along their way.
	var ahead := Engine.get_physics_interpolation_fraction() / Engine.physics_ticks_per_second
	multimesh.visible_instance_count = _bolts.size()
	for i in _bolts.size():
		var bolt := _bolts[i]
		var flown := bolt.velocity.length() * (LIFE - bolt.left + ahead)
		multimesh.set_instance_transform(i, Transform3D(
				_along(bolt.velocity, minf(flown, LENGTH)), bolt.place + bolt.velocity * ahead))


## Points the bolt the way it flies. Its mesh is a capsule, which is long in Y.
static func _along(velocity: Vector3, length: float) -> Basis:
	return Basis(Quaternion(Vector3.UP, velocity.normalized())).scaled_local(Vector3(1.0, maxf(length, 0.01), 1.0))


func _meets_something(space: PhysicsDirectSpaceState3D, bolt: Bolt, delta: float) -> bool:
	var next := bolt.place + bolt.velocity * delta
	var ray := PhysicsRayQueryParameters3D.create(bolt.place, next, Layers.SOLID | Layers.PLAYER)
	ray.collide_with_areas = true
	ray.hit_from_inside = false
	var hit := space.intersect_ray(ray)
	if hit.is_empty():
		bolt.place = next
		return false
	var struck := hit.collider as Hurtbox
	if struck:
		struck.strike(Hit.new(bolt.damage, hit.position, bolt.velocity.normalized()))
	burst.emit(hit.position, hit.normal, struck)
	return true
