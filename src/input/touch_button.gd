class_name TouchButton
extends RefCounted
## A round button on the screen. Its place is measured from the lower right corner.

var from_corner: Vector2
var radius: float
var icon: Callable ## Draws it: func(canvas: CanvasItem, middle: Vector2, radius: float, colour: Color).
var finger := -1


func _init(place: Vector2, size: float, picture: Callable) -> void:
	from_corner = place
	radius = size
	icon = picture


func middle(screen: Vector2) -> Vector2:
	return screen - from_corner


## Fingers are not exact, so a little outside counts too.
func has_place(place: Vector2, screen: Vector2) -> bool:
	return place.distance_to(middle(screen)) < radius * 1.2


func is_held() -> bool:
	return finger >= 0


func draw(canvas: CanvasItem, screen: Vector2, colour: Color) -> void:
	var at := middle(screen)
	canvas.draw_circle(at, radius, Color(colour, 0.34 if is_held() else 0.13))
	canvas.draw_arc(at, radius, 0.0, TAU, 48, Color(colour, 0.85 if is_held() else 0.5), 2.5, true)
	icon.call(canvas, at, radius, Color(colour, 0.95))
