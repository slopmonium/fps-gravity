class_name Wordmark
extends Control
## The name of the game: a surface between its two halves, and the way one falls onto it.

const TALL := 132

@onready var _font := get_theme_font(&"font", &"Heading")


func _ready() -> void:
	custom_minimum_size = Vector2(_font.get_string_size("NORMAL", HORIZONTAL_ALIGNMENT_LEFT, -1, TALL).x, TALL * 1.72)


func _draw() -> void:
	var line := TALL * 0.80
	var anti := _font.get_string_size("ANTI", HORIZONTAL_ALIGNMENT_LEFT, -1, TALL).x
	draw_string(_font, Vector2(0, line - 12), "ANTI", HORIZONTAL_ALIGNMENT_LEFT, -1, TALL, Palette.ICE)
	draw_rect(Rect2(0, line, size.x, 6), Palette.CYAN)
	draw_string(_font, Vector2(0, line + TALL * 0.84), "NORMAL", HORIZONTAL_ALIGNMENT_LEFT, -1, TALL, Palette.ICE)
	var tip := Vector2((anti + size.x) * 0.5, line - 10)
	draw_line(tip - Vector2(0, TALL * 0.62), tip - Vector2(0, 10), Palette.CYAN, 6.0, true)
	draw_polyline([tip + Vector2(-24, -28), tip + Vector2(0, -4), tip + Vector2(24, -28)], Palette.CYAN, 6.0, true)
