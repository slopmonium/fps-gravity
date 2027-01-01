class_name Music
extends Node
## Fades between a calm piece and one for fights.

const FADE := 1.4 ## Seconds.
const SILENT := -60.0

@export var battle: Battle
@export var run: Run

@onready var _calm: AudioStreamPlayer = $Calm
@onready var _fight: AudioStreamPlayer = $Fight

var _tween: Tween


func _ready() -> void:
	battle.wave_started.connect(func(_number: int, _total: int) -> void: _turn_to(_fight))
	battle.stopped.connect(func() -> void: _turn_to(_calm))
	run.room_cleared.connect(func(_index: int) -> void: _turn_to(_calm))
	_calm.play()


func _turn_to(piece: AudioStreamPlayer) -> void:
	if piece.playing and piece.volume_db > SILENT * 0.5 and _tween == null:
		return
	var other := _calm if piece == _fight else _fight
	if not piece.playing:
		piece.volume_db = SILENT * 0.5
		piece.play()
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(piece, "volume_db", 0.0, FADE * 0.5)
	_tween.parallel().tween_property(other, "volume_db", SILENT, FADE)
	_tween.tween_callback(func() -> void:
		other.stop()
		_tween = null)
