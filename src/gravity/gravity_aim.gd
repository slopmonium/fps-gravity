class_name GravityAim
extends RefCounted
## Finds what gravity would switch to along a line of sight. Props and enemies do not count.

const REACH := 200.0


static func look(space: PhysicsDirectSpaceState3D, from: Vector3, direction: Vector3) -> GravityTarget:
	var ray := PhysicsRayQueryParameters3D.create(from, from + direction * REACH, Layers.GRAVITY)
	var hit := space.intersect_ray(ray)
	if hit.is_empty() or hit.normal == Vector3.ZERO:
		return null
	return GravityTarget.new(hit.position, hit.normal, hit.collider as GravityCylinder)
