@abstract
class_name GravityField
extends RefCounted
## Answers one question: which way is down here?

## Down at a place in the world, as a unit vector.
@abstract func down_at(place: Vector3) -> Vector3
