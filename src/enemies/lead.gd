class_name Lead
## Where to aim at something that moves.


## The place where a bolt of a given speed meets a target that keeps its velocity.
static func meet(from: Vector3, at: Vector3, velocity: Vector3, speed: float) -> Vector3:
	var place := at
	for i in 3:
		place = at + velocity * (from.distance_to(place) / speed)
	return place
