class_name EffectPool
extends Node3D
## Keeps some copies of an effect and plays them in turn.

@export var effect: PackedScene
@export var copies := 8

var _effects: Array[Effect] = []
var _next := 0


func _ready() -> void:
	for i in copies:
		var made: Effect = effect.instantiate()
		_effects.append(made)
		add_child(made)


## Plays the effect somewhere and returns it, for those that take more than a place.
func play(where: Transform3D) -> Effect:
	var chosen := _effects[_next]
	_next = (_next + 1) % _effects.size()
	chosen.global_transform = where
	chosen.play()
	return chosen


## Looking along `up` from a surface.
func play_on(point: Vector3, up: Vector3, size := 1.0) -> Effect:
	var side := Vector3.UP if absf(up.y) < 0.9 else Vector3.RIGHT
	var basis := Basis.looking_at(-up, side) * Basis(Vector3.RIGHT, PI / 2)
	return play(Transform3D(basis.scaled_local(Vector3.ONE * size), point))
