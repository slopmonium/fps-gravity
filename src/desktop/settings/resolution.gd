class_name Resolution
extends Node
## Draws the 3D picture smaller than the screen and sharpens it up again, which saves a lot of time.

const KEY := &"resolution"


func _ready() -> void:
	Settings.changed.connect(func(which: StringName) -> void:
		if which == KEY:
			_use())
	_use()


func _use() -> void:
	var share: float = Settings.value(KEY)
	get_viewport().scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if share < 1.0 else Viewport.SCALING_3D_MODE_BILINEAR
	get_viewport().scaling_3d_scale = share
