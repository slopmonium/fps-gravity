class_name Burst
extends Effect
## An effect made of parts that run side by side, and of particles.

var _parts: Array[EffectPart] = []


func _ready() -> void:
	super()
	for child in get_children():
		if child is EffectPart:
			_parts.append(child)


func play() -> void:
	for part in _parts:
		part.start()
	super()


func _show_at(moment: float) -> void:
	for part in _parts:
		part.show_after(moment * time)
