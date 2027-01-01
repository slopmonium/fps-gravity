class_name Vitals
extends Control
## Shield and health as two rows of cells. All edges follow the same slant.

const CELLS := 12
const GAP := 4.0
const SLANT := 0.35 ## How far to the right an edge goes for each unit up.
const MARGIN := 7.0
const NUMBER := 58.0 ## The space for the points on the right.
const SHIELD_ROW := Vector2(0.0, 9.0) ## Top and height.
const HEALTH_ROW := Vector2(14.0, 20.0)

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
	var wide := size.x - NUMBER
	var tall := HEALTH_ROW.x + HEALTH_ROW.y
	_cell(-MARGIN, -MARGIN, wide + 2.0 * MARGIN, tall + 2.0 * MARGIN, Color(Palette.NIGHT, 0.5))
	var low := _health < 0.35
	var colour := Palette.HEALTH.lerp(Palette.DANGER, 0.5 + 0.5 * sin(_pulse)) if low else Palette.HEALTH
	_row(SHIELD_ROW, wide, _shield, Palette.CYAN)
	_row(HEALTH_ROW, wide, _health, colour)
	var font := get_theme_font(&"font", &"Heading")
	var place := Vector2(wide + 2.5 * MARGIN, tall)
	draw_string_outline(font, place, str(_points), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, 7, Color(Palette.NIGHT, 0.6))
	draw_string(font, place, str(_points), HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Palette.ICE)


func _row(row: Vector2, wide: float, share: float, colour: Color) -> void:
	var step := (wide + GAP) / CELLS
	for i in CELLS:
		var full := clampf(share * CELLS - i, 0.0, 1.0)
		_cell(i * step, row.x, step - GAP, row.y, Color(Palette.ICE, 0.14))
		if full > 0.0:
			_cell(i * step, row.x, (step - GAP) * full, row.y, colour)


## A box that leans. `left` is where its edge would meet the foot of the health row.
func _cell(left: float, top: float, wide: float, tall: float, colour: Color) -> void:
	var foot := HEALTH_ROW.x + HEALTH_ROW.y
	var upper := Vector2(left + (foot - top) * SLANT, top)
	var lower := Vector2(left + (foot - top - tall) * SLANT, top + tall)
	draw_colored_polygon([upper, upper + Vector2(wide, 0), lower + Vector2(wide, 0), lower], colour)
