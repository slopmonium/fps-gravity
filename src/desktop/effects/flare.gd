class_name Flare
extends Effect
## Sparks and smoke that the graphics card moves, and the light they throw on everything around.

@export var lamp: OmniLight3D
@export var brightness := 3.0
@export var lamp_time := 0.2 ## Seconds.


func play() -> void:
	super()
	for child in get_children():
		if child is GPUParticles3D:
			(child as GPUParticles3D).restart()


func _show_at(moment: float) -> void:
	var left := maxf(0.0, 1.0 - moment * time / lamp_time)
	lamp.visible = left > 0.0
	lamp.light_energy = brightness * left * left
