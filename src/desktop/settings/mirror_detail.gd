class_name MirrorDetail
extends Detail
## Reflections. Shiny things always reflect a picture of their room. From level 1 on, they also reflect what is on the screen.

const STEPS: Array[int] = [0, 48, 96, 192] ## How far a reflection is followed.
const SMOOTHEST_FULL := 2 ## From this level on, each pixel gets its own.

@export var look: Environment


func _use(level: int) -> void:
	look.ssr_enabled = level > 0
	look.ssr_max_steps = maxi(1, STEPS[level])
	RenderingServer.environment_set_ssr_half_size(level < SMOOTHEST_FULL)
