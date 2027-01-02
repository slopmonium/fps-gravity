class_name Graphics
extends Node
## Fits the drawing to the chosen quality: how many pixels, smooth edges, glow and the grain of surfaces.

const LINES: Dictionary[int, int] = { ## Most lines of pixels that the 3D picture gets.
	Settings.Quality.LOW: 480,
	Settings.Quality.MEDIUM: 720,
	Settings.Quality.HIGH: 1440,
	Settings.Quality.ULTRA: 2160,
}

@export var world: WorldEnvironment


func _ready() -> void:
	Settings.changed.connect(func(key: StringName) -> void:
		if key == &"quality":
			_apply())
	get_viewport().size_changed.connect(_apply)
	_apply()


func _apply() -> void:
	var quality: int = Settings.value(&"quality")
	var view := get_viewport()
	var lines := view.get_visible_rect().size.y * view.get_screen_transform().get_scale().y
	view.scaling_3d_scale = clampf(LINES[quality] / maxf(1.0, lines), 0.25, 1.0)
	view.msaa_3d = Viewport.MSAA_2X if quality >= Settings.Quality.HIGH else Viewport.MSAA_DISABLED
	world.environment.glow_enabled = quality != Settings.Quality.LOW
	RenderingServer.global_shader_parameter_set(&"fine_grain", quality != Settings.Quality.LOW)
