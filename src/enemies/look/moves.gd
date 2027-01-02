class_name Moves
extends AnimationTree
## Mixes the moves of a robot that were made in Blender: its guns come out before it shoots and go back in
## some time later, and single moves such as a bite are laid over what it does otherwise.

const STAYS_OUT := 1.4 ## Seconds after the last shot.
const SPEED := 13.0

var _out_for := 0.0
var _out := 0.0


func _process(delta: float) -> void:
	_out_for -= delta
	_out = lerpf(1.0 if _out_for > 0.0 else 0.0, _out, exp(-SPEED * delta))
	set(&"parameters/fold/blend_amount", _out)


func draw_guns(time: float) -> void:
	_out_for = time + STAYS_OUT


func shoot(_muzzle: Node3D) -> void:
	_out_for = STAYS_OUT


func crouch(_time: float) -> void:
	_act(&"crouch")


func bite(_time: float) -> void:
	_act(&"bite")


func land() -> void:
	_act(&"land")


func _act(move: StringName) -> void:
	set("parameters/%s/request" % move, AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE)
