class_name DamageArcs
extends Control
## Red arcs around the middle that point to where blows came from, and a red edge when it hurts.

const TIME := 0.9

var _blows: Array[Dictionary] = []
var _player: Player
var _edge := 0.0


func follow(player: Player) -> void:
	_player = player
	player.armour.struck.connect(_on_struck)
	player.health.hurt.connect(func(_amount: float) -> void: _edge = 1.0)


func _on_struck(hit: Hit) -> void:
	_blows.append({way = -hit.direction, left = TIME})
	if _blows.size() > 8:
		_blows.pop_front()


func _process(delta: float) -> void:
	if _blows.is_empty() and _edge <= 0.0:
		return
	for blow in _blows:
		blow.left -= delta
	_blows = _blows.filter(func(blow: Dictionary) -> bool: return blow.left > 0.0)
	_edge = maxf(0.0, _edge - delta * 1.8)
	queue_redraw()


func _draw() -> void:
	var view := _player.view.global_basis.inverse() if _player else Basis.IDENTITY
	for blow in _blows:
		var way: Vector3 = view * blow.way
		var angle := atan2(way.z, way.x)
		draw_arc(size * 0.5, 130.0, angle - 0.28, angle + 0.28, 16, Color(Palette.DANGER, blow.left / TIME * 0.9), 7.0, true)
	if _edge > 0.0:
		for i in 14:
			draw_rect(Rect2(Vector2.ONE * i * 5.0, size - Vector2.ONE * i * 10.0), Color(Palette.DANGER, _edge * 0.28 * pow(1.0 - i / 14.0, 2.0)), false, 5.0)
