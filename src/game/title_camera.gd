class_name TitleCamera
extends Camera3D
## Looks around the atrium, and changes its mind about what is down now and then.

const TURN := 0.05 ## Radians per second.
const PATIENCE := 8.0
const ROLL_TIME := 1.6

var _yaw := 0.0
var _roll := 0.0
var _since := 0.0


func _ready() -> void:
	_yaw = rotation.y


func _process(delta: float) -> void:
	if not current:
		return
	_yaw += TURN * delta
	_since += delta
	if _since > PATIENCE and not Settings.value(&"calm_camera"):
		_since = 0.0
		create_tween().tween_property(self, ^"_roll", _roll + PI, ROLL_TIME) \
				.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	basis = Basis(Vector3.UP, _yaw) * Basis(Vector3.BACK, _roll) * Basis(Vector3.RIGHT, -0.12)
