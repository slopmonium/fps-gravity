class_name Curtain
extends ColorRect
## Hides the picture for a moment while the game changes places, then fades. What is behind it has time to settle.

const FADE := 0.45
const LONGEST_STEP := 0.05 ## The first pictures take long, and the fade should still be seen.

var _closed_for := 0.0


func _ready() -> void:
	drop(0.6)


func drop(closed_for := 0.12) -> void:
	_closed_for = maxf(_closed_for, closed_for)
	modulate.a = 1.0
	visible = true


func _process(delta: float) -> void:
	delta = minf(delta, LONGEST_STEP)
	if _closed_for > 0.0:
		_closed_for -= delta
	elif visible:
		modulate.a -= delta / FADE
		visible = modulate.a > 0.0
