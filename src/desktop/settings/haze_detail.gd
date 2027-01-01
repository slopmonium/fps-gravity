class_name HazeDetail
extends Detail
## A thin haze in the air, in which light can be seen.

const SIZES: Array[int] = [0, 64, 96, 160] ## How many cells of air there are across the screen.
const DEPTHS: Array[int] = [0, 48, 64, 128]

@export var look: Environment


func _use(level: int) -> void:
	look.volumetric_fog_enabled = level > 0
	if level > 0:
		RenderingServer.environment_set_volumetric_fog_volume_size(SIZES[level], DEPTHS[level])
