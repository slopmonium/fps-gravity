class_name Vitals
extends Control
## Shield and health as two rows of slanted cells.

const CELLS := 12
const SLANT := 7.0

var _shield := 1.0
var _health := 1.0
var _points := 100
var _pulse := 0.0


func follow(health: Health, shield: Shield) -> void:
	health.changed.connect(func(now: float, most: float) -> void:
		_health = now / most
		_points = ceili(now)
		queue_redraw())
	shield.changed.connect(func(now: float, most: float) -> void:
		_shield = now / most
		queue_redraw())


func _process(delta: float) -> void:
	if _health < 0.35:
		_pulse += delta * 7.0
		queue_redraw()


func _draw() -> void:
	_cell(Vector2(-8, -7), size.x - 46.0, size.y + 11.0, 15.0, Color(Palette.NIGHT, 0.5))
	var low := _health < 0.35
	var colour := Palette.HEALTH.lerp(Palette.DANGER, 0.5 + 0.5 * sin(_pulse)) if low else Palette.HEALTH
	_row(0.0, 9.0, _shield, Palette.CYAN)
	_row(15.0, 20.0, _health, colour)
	var font := get_theme_font(&"font", &"Heading")
	var place := Vector2(size.x - 46.0, 34.0)
	draw_string_outline(font, place, str(_points), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, 7, Color(Palette.NIGHT, 0.6))
	draw_string(font, place, str(_points), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Palette.ICE)


func _row(top: float, tall: float, share: float, colour: Color) -> void:
	var wide := (size.x - 58.0 - SLANT) / CELLS
	var slant := SLANT * tall / 20.0
	for i in CELLS:
		var full := clampf(share * CELLS - i, 0.0, 1.0)
		_cell(Vector2(i * wide, top), wide - 4.0, tall, slant, Color(Palette.ICE, 0.14))
		if full > 0.0:
			_cell(Vector2(i * wide, top), (wide - 4.0) * full, tall, slant, colour)


func _cell(at: Vector2, wide: float, tall: float, slant: float, colour: Color) -> void:
	draw_colored_polygon([at + Vector2(slant, 0), at + Vector2(slant + wide, 0), at + Vector2(wide, tall), at + Vector2(0, tall)], colour)
