class_name BossBar
extends Control
## The health of a robot that has a name.

var _share := 1.0
var _title := ""


func _ready() -> void:
	visible = false


func follow(robot: Robot) -> void:
	_title = robot.title
	_share = 1.0
	visible = true
	robot.health.changed.connect(func(now: float, most: float) -> void:
		_share = now / most
		queue_redraw())
	robot.health.died.connect(func() -> void: visible = false)
	robot.tree_exited.connect(func() -> void: visible = false)
	queue_redraw()


func _draw() -> void:
	var font := get_theme_font(&"font", &"Heading")
	draw_string_outline(font, Vector2(0, 18), _title, HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, 7, Color(Palette.NIGHT, 0.6))
	draw_string(font, Vector2(0, 18), _title, HORIZONTAL_ALIGNMENT_CENTER, size.x, 20, Palette.ICE)
	draw_rect(Rect2(-3, 23, size.x + 6, 16), Color(Palette.NIGHT, 0.6))
	draw_rect(Rect2(0, 26, size.x * _share, 10), Palette.DANGER)
