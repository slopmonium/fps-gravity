extends Node
## Puts the game together: introduces the parts that do not know each other.

@onready var _stage: Stage = $Stage
@onready var _battle: Battle = $Battle
@onready var _run: Run = $Run
@onready var _score: Score = $Score
@onready var _flow: GameFlow = $Flow
@onready var _hud: Hud = $Interface/Hud
@onready var _touch: TouchControls = $Interface/Touch
@onready var _devices: InputDevices = $Interface/Devices


func _ready() -> void:
	_devices.changed.connect(_hud.arrange)
	_devices.serve(_stage.player.intent)
	_hud.arrange(_devices.is_touch)
	_hud.follow(_stage.player, _stage.rifle, _battle, _score)
	_touch.pause_pressed.connect(_flow.pause)
	($Interface/TurnHint as TurnHint).shown.connect(_flow.pause)
	($PointerWatch as PointerWatch).lost.connect(_flow.pause)
	_battle.wave_started.connect(func(_number: int, _total: int) -> void:
		_stage.supplies.lay_out(_stage.station.rooms[_run.index]))
	_run.room_entered.connect(func(_index: int, _plan: RoomPlan) -> void: _score.mark())


func _process(_delta: float) -> void:
	_hud.visible = _flow.state == GameFlow.State.PLAYING or _flow.state == GameFlow.State.FALLEN
