class_name CameraFeel
extends Camera3D
## Widens the view while falling fast and shakes it when something heavy happens.

@export var player: Player
@export var armour: Armour

var _shake := 0.0


func _ready() -> void:
	armour.struck.connect(func(hit: Hit) -> void: shake(clampf(hit.damage * 0.012, 0.05, 0.3)))


func shake(strength: float) -> void:
	_shake = maxf(_shake, strength)


func _process(delta: float) -> void:
	var calm: bool = Settings.value(&"calm_camera")
	var falling := clampf((player.velocity.length() - 12.0) / 20.0, 0.0, 1.0)
	var wanted: float = Settings.value(&"field_of_view") + (0.0 if calm else falling * 12.0)
	fov = lerpf(fov, wanted, 1.0 - exp(-7.0 * delta))
	_shake = move_toward(_shake, 0.0, delta * 0.8)
	var amount := 0.0 if calm else _shake * _shake
	rotation = Vector3(randf_range(-amount, amount), randf_range(-amount, amount), randf_range(-amount, amount)) * 0.6
