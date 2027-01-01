class_name Sight
## Whether one place can be seen from another. Only solid things are in the way.


static func is_clear(world: World3D, from: Vector3, to: Vector3) -> bool:
	return world.direct_space_state.intersect_ray(
			PhysicsRayQueryParameters3D.create(from, to, Layers.SOLID)).is_empty()
