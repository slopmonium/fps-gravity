class_name Crosshair
extends Control
## The middle of the view: where shots go, how hot the rifle is, and whether a shot struck.

const HIT_TIME := 0.16

var _heat := 0.0
var _locked := false
var _hit := 0.0
var _strong := false


func follow(rifle: Rifle) -> void:
	rifle.fired.connect(_on_fired)
	rifle.heat.changed.connect(_on_heat)
	rifle.heat.overheated.connect(func() -> void: _locked = true)
	rifle.heat.recovered.connect(func() -> void: _locked = false)


func _on_fired(_end: Vector3, _normal: Vector3, struck: Hurtbox) -> void:
	if struck:
		_hit = HIT_TIME
		_strong = struck.is_weak_spot()
		queue_redraw()


func _on_heat(heat: float) -> void:
	if heat != _heat:
		_heat = heat
		queue_redraw()


func _process(delta: float) -> void:
	if _hit > 0.0:
		_hit -= delta
		queue_redraw()


func _draw() -> void:
	var at := size * 0.5
	var gap := 7.0 + _heat * 9.0
	var colour := Palette.DANGER if _locked else Palette.ICE
	for way: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		draw_line(at + way * gap, at + way * (gap + 8.0), Color(Palette.NIGHT, 0.75), 5.0)
		draw_line(at + way * gap, at + way * (gap + 8.0), colour, 2.0)
	draw_circle(at, 3.2, Color(Palette.NIGHT, 0.75))
	draw_circle(at, 1.8, colour)
	if _heat > 0.01:
		var from := deg_to_rad(50.0)
		var hot := Palette.DANGER if _locked else Palette.ICE.lerp(Palette.DANGER, _heat * _heat)
		draw_arc(at, 40.0, -from, from, 24, Color(Palette.NIGHT, 0.5), 7.0, true)
		draw_arc(at, 40.0, from, from - 2.0 * from * _heat, 24, hot, 4.0, true)
	if _hit > 0.0:
		var spread := 9.0 + 8.0 * (1.0 - _hit / HIT_TIME)
		var mark := Palette.GOLD if _strong else Color.WHITE
		for way: Vector2 in [Vector2(1, 1), Vector2(1, -1), Vector2(-1, 1), Vector2(-1, -1)]:
			draw_line(at + way * spread * 0.7, at + way * (spread * 0.7 + 6.0), mark, 2.5, true)
