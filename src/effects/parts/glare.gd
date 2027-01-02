class_name Glare
extends EffectPart
## Lights up what is around for a moment.

@export var lamp: OmniLight3D
@export var brightness := 3.0


func _show_at(moment: float) -> void:
	lamp.light_energy = brightness * (1.0 - moment) * (1.0 - moment)
