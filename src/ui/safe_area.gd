class_name SafeArea
extends Control
## Fills its parent except where a notch or the home bar would cover what is in it.


func _ready() -> void:
	ScreenEdges.changed.connect(_fit)
	_fit()


func _fit() -> void:
	var edges: Vector4 = ScreenEdges.margins
	set_anchors_preset(Control.PRESET_FULL_RECT)
	offset_left = edges.x
	offset_top = edges.y
	offset_right = -edges.z
	offset_bottom = -edges.w
