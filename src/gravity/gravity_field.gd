@abstract
class_name GravityField
extends RefCounted
## Answers one question: which way is down here?

## Down at a place in the world, as a unit vector.
@abstract func down_at(place: Vector3) -> Vector3


## The shortest way along the floor from one place to above or below another. As long as the walk.
@abstract func way(from: Vector3, to: Vector3) -> Vector3
