class_name AutoQuality
extends Node
## Lowers the quality when the game runs too slowly, unless the player chose one themselves.

const PATIENCE := 4.0

var _too_slow := 50.0 if OS.has_feature("pc") else 38.0 ## Pictures per second.
var _slow_for := 0.0


func _process(delta: float) -> void:
	if not Settings.value(&"auto_quality") or delta > 0.5:
		return
	_slow_for = _slow_for + delta if Engine.get_frames_per_second() < _too_slow else 0.0
	if _slow_for > PATIENCE:
		_slow_for = -PATIENCE # Give the new quality time to show.
		Settings.set_value(&"quality", maxi(Settings.Quality.LOW, Settings.value(&"quality") - 1))
