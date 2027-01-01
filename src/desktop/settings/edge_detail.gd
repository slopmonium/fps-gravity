class_name EdgeDetail
extends Detail
## Keeps the edges of things from looking like stairs.

const SAMPLES: Array[Viewport.MSAA] = [
	Viewport.MSAA_DISABLED, Viewport.MSAA_DISABLED, Viewport.MSAA_2X, Viewport.MSAA_4X]


func _use(level: int) -> void:
	get_viewport().msaa_3d = SAMPLES[level]
	get_viewport().screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA if level > 0 else Viewport.SCREEN_SPACE_AA_DISABLED
