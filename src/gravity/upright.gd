class_name Upright
extends RefCounted
## Turns a body, smoothly, until its up is opposite to gravity.

const ACCELERATION := 70.0 ## rad/s²
const TOP_SPEED := 9.0 ## rad/s

var _speed := 0.0


## The next orientation on the way to `up`. Eases in and out, and keeps up with a curved floor.
func step(basis: Basis, up: Vector3, facing: Vector3, delta: float) -> Basis:
	var angle := basis.y.angle_to(up)
	_speed = minf(_speed + ACCELERATION * delta, minf(TOP_SPEED, sqrt(2.0 * ACCELERATION * angle)))
	return turned(basis, up, _speed * delta, facing)


## The shortest turn of `basis` that brings its up closer to `up`, by at most `max_angle`.
## When up and down swap places every way round is equally short: then it rolls about `facing`,
## so that whoever turns keeps looking the same way.
static func turned(basis: Basis, up: Vector3, max_angle: float, facing: Vector3) -> Basis:
	var angle := basis.y.angle_to(up)
	if angle < 1e-4:
		return basis.orthonormalized()
	var axis := basis.y.cross(up)
	if angle > PI - 0.05 or axis.length_squared() < 1e-8:
		axis = facing.slide(basis.y)
		if axis.length_squared() < 1e-6:
			axis = basis.z
	return (Basis(axis.normalized(), minf(angle, max_angle)) * basis).orthonormalized()
