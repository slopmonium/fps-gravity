class_name ShadowDetail
extends Detail
## How many lamps cast shadows, and how fine and soft those are.

const LAMPS: Array[int] = [3, 6, 12, 24] ## In each room.
const SIZES: Array[int] = [2048, 4096, 4096, 8192] ## Of the pictures that shadows are kept in.
const SOFTNESS: Array[RenderingServer.ShadowQuality] = [
	RenderingServer.SHADOW_QUALITY_SOFT_LOW,
	RenderingServer.SHADOW_QUALITY_SOFT_MEDIUM,
	RenderingServer.SHADOW_QUALITY_SOFT_HIGH,
	RenderingServer.SHADOW_QUALITY_SOFT_ULTRA,
]

@export var lamps: StationLamps


func _use(level: int) -> void:
	lamps.cast_shadows(LAMPS[level])
	RenderingServer.directional_shadow_atlas_set_size(SIZES[level], true)
	RenderingServer.directional_soft_shadow_filter_set_quality(SOFTNESS[level])
	RenderingServer.positional_soft_shadow_filter_set_quality(SOFTNESS[level])
	var view := get_viewport()
	view.positional_shadow_atlas_size = SIZES[level]
	view.set_positional_shadow_atlas_quadrant_subdiv(0, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4)
	view.set_positional_shadow_atlas_quadrant_subdiv(1, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4)
	view.set_positional_shadow_atlas_quadrant_subdiv(2, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_4)
	view.set_positional_shadow_atlas_quadrant_subdiv(3, Viewport.SHADOW_ATLAS_QUADRANT_SUBDIV_16)
