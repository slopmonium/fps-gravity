class_name LightDetail
extends Detail
## Whether the lamps of the rooms are real, and how well light bounces off small things. Off walls it is baked.

enum { BAKED, MEDIUM, HIGH, ULTRA }

@export var light: StationLight


func _use(level: int) -> void:
	light.use_lamps(level != BAKED)
	if level == BAKED:
		return
	light.look.ssil_enabled = level != MEDIUM
	RenderingServer.environment_set_ssil_quality(RenderingServer.ENV_SSIL_QUALITY_MEDIUM, level != ULTRA, 0.5, 4, 50.0, 300.0)
