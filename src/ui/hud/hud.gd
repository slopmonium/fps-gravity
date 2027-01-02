class_name Hud
extends Control
## All that is drawn over the game while playing. Each part follows what it shows.

@onready var crosshair: Crosshair = $Crosshair
@onready var banner: Banner = $Banner
@onready var way_marker: WayMarker = $WayMarker
@onready var _vitals: Vitals = $Edges/Vitals
@onready var _arcs: DamageArcs = $DamageArcs
@onready var _score: ScoreLabel = $Edges/Score
@onready var _wave: Label = $Edges/Wave
@onready var _boss: BossBar = $Edges/BossBar
@onready var _pointer_hint: PointerHint = $PointerHint

var _wave_text := ""


func follow(player: Player, rifle: Rifle, battle: Battle, score: Score) -> void:
	crosshair.follow(rifle)
	_vitals.follow(player.health, player.shield)
	_arcs.follow(player)
	_score.follow(score)
	battle.wave_started.connect(func(number: int, total: int) -> void:
		_wave_text = "WAVE %d/%d" % [number, total]
		banner.tell(_wave_text, "", 1.2))
	battle.robots_left.connect(func(count: int) -> void:
		_wave.text = "%s    %d LEFT" % [_wave_text, count] if count > 0 else "")
	battle.robot_appeared.connect(func(robot: Robot) -> void:
		if robot.title != "":
			_boss.follow(robot))


## What only matters in a fight is hidden on a walk.
func show_fight(yes: bool) -> void:
	_vitals.visible = yes
	_score.visible = yes
	_wave.visible = yes


func clear_wave() -> void:
	_wave.text = ""


## Thumbs cover the lower corners, so on touch screens everything moves up.
func arrange(for_touch: bool) -> void:
	_pointer_hint.is_touch = for_touch
	_vitals.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT if for_touch else Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_KEEP_SIZE, 34)
	_score.offset_right = -110.0 if for_touch else -34.0
	_score.offset_left = _score.offset_right - 260.0
