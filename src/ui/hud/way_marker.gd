class_name WayMarker
extends Control
## Points to a place in the station, also when it is out of view.

const EDGE := 90.0

var goal: Variant = null: ## A Vector3, or null for none.
	set(value):
		goal = value
		visible = value != null

var _place := Vector2.ZERO
var _outside := false
var _way := Vector2.UP


func _ready() -> void:
	goal = null


func _process(_delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	if goal == null or camera == null:
		return
	var local := camera.global_transform.affine_inverse() * (goal as Vector3)
	var middle := size * 0.5
	var flat := Vector2(local.x, -local.y)
	_way = flat.normalized() if flat.length_squared() > 1e-4 else Vector2.UP
	if local.z < 0.0:
		_place = camera.unproject_position(goal)
		_outside = not Rect2(Vector2.ONE * EDGE, size - Vector2.ONE * EDGE * 2.0).has_point(_place)
	else:
		_outside = true
	if _outside:
		var room := middle - Vector2.ONE * EDGE
		_place = middle + _way * minf(room.x / maxf(0.001, absf(_way.x)), room.y / maxf(0.001, absf(_way.y)))
	queue_redraw()


func _draw() -> void:
	var beat := 1.0 + 0.08 * sin(Time.get_ticks_msec() * 0.006)
	var r := 13.0 * beat
	var diamond: PackedVector2Array = [_place + Vector2(0, -r), _place + Vector2(r, 0), _place + Vector2(0, r), _place + Vector2(-r, 0)]
	draw_colored_polygon(diamond, Color(Palette.HEALTH, 0.35))
	diamond.append(diamond[0])
	draw_polyline(diamond, Palette.HEALTH, 2.5, true)
	if _outside:
		var tip := _place + _way * (r + 20.0)
		var side := _way.orthogonal() * 9.0
		draw_colored_polygon([tip, tip - _way * 13.0 + side, tip - _way * 13.0 - side], Palette.HEALTH)
	else:
		var camera := get_viewport().get_camera_3d()
		var metres := "%d m" % roundi(camera.global_position.distance_to(goal))
		draw_string_outline(get_theme_default_font(), _place + Vector2(-40, r + 24.0), metres, HORIZONTAL_ALIGNMENT_CENTER, 80, 18, 7, Color(Palette.NIGHT, 0.85))
		draw_string(get_theme_default_font(), _place + Vector2(-40, r + 24.0), metres, HORIZONTAL_ALIGNMENT_CENTER, 80, 18, Palette.ICE)
