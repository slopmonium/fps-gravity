class_name LightDetail
extends Detail
## Whether the lamps of the rooms are real, and how well light bounces off walls.

enum { BAKED, MEDIUM, HIGH, ULTRA }

const RAYS: Dictionary[int, RenderingServer.EnvironmentSDFGIRayCount] = {
	MEDIUM: RenderingServer.ENV_SDFGI_RAY_COUNT_16,
	HIGH: RenderingServer.ENV_SDFGI_RAY_COUNT_32,
	ULTRA: RenderingServer.ENV_SDFGI_RAY_COUNT_64,
}

@export var light: StationLight


func _use(level: int) -> void:
	light.use_lamps(level != BAKED)
	if level == BAKED:
		return
	light.look.ssil_enabled = level != MEDIUM
	RenderingServer.gi_set_use_half_resolution(level != ULTRA)
	RenderingServer.environment_set_sdfgi_ray_count(RAYS[level])
