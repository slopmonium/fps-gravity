class_name ScoreLabel
extends VBoxContainer
## The points, and a note about the last ones.

const NOTE_TIME := 1.2

@onready var _points: Label = $Points
@onready var _note: Label = $Note

var _left := 0.0


func follow(score: Score) -> void:
	score.changed.connect(func(points: int) -> void: _points.text = str(points))
	score.scored.connect(_on_scored)
	_points.text = str(score.points)


func _on_scored(points: int, in_air: bool) -> void:
	_note.text = "+%d  MID-AIR x%d" % [points, Score.IN_AIR] if in_air else "+%d" % points
	_note.add_theme_color_override(&"font_color", Palette.GOLD if in_air else Palette.ICE)
	_left = NOTE_TIME


func _process(delta: float) -> void:
	_left = maxf(0.0, _left - delta)
	_note.modulate.a = minf(1.0, _left * 3.0)
