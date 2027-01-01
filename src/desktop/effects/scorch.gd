class_name Scorch
extends Effect
## A burnt mark on a wall. It glows at first and fades away in the end.

const FADES_FROM := 0.75

@export var mark: Decal
@export var glow := 4.0
@export var glows_for := 0.9 ## Seconds.


func play() -> void:
	super()
	mark.rotation.y = randf() * TAU


func _show_at(moment: float) -> void:
	var hot := maxf(0.0, 1.0 - moment * time / glows_for)
	mark.emission_energy = glow * hot * hot
	mark.modulate.a = 1.0 - smoothstep(FADES_FROM, 1.0, moment)
