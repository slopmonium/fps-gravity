class_name TouchIcons
## Pictures for the touch buttons.


static func fire(canvas: CanvasItem, at: Vector2, radius: float, colour: Color) -> void:
	canvas.draw_arc(at, radius * 0.36, 0.0, TAU, 32, colour, 3.0, true)
	for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		canvas.draw_line(at + way * radius * 0.24, at + way * radius * 0.54, colour, 3.0, true)
	canvas.draw_circle(at, 3.0, colour)


static func jump(canvas: CanvasItem, at: Vector2, radius: float, colour: Color) -> void:
	var r := radius * 0.4
	for y: float in [-0.35, 0.35]:
		canvas.draw_polyline([at + Vector2(-r, r * (y + 0.45)), at + Vector2(0, r * (y - 0.45)), at + Vector2(r, r * (y + 0.45))], colour, 3.5, true)


## A surface and an arrow that falls onto it sideways.
static func gravity(canvas: CanvasItem, at: Vector2, radius: float, colour: Color) -> void:
	var r := radius * 0.5
	canvas.draw_line(at + Vector2(r, -r), at + Vector2(r, r), colour, 5.0, true)
	canvas.draw_line(at + Vector2(-r, 0), at + Vector2(r * 0.55, 0), colour, 3.5, true)
	canvas.draw_polyline([at + Vector2(r * 0.1, -r * 0.45), at + Vector2(r * 0.6, 0), at + Vector2(r * 0.1, r * 0.45)], colour, 3.5, true)


static func pause(canvas: CanvasItem, at: Vector2, radius: float, colour: Color) -> void:
	for x: float in [-0.2, 0.2]:
		canvas.draw_line(at + Vector2(x, -0.3) * radius, at + Vector2(x, 0.3) * radius, colour, 4.0, true)
