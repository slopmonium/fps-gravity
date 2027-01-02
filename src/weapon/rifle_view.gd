class_name RifleView
extends Node3D
## Moves the rifle and the hands that hold it, as the player sees them.

const HEAT_MATERIAL := "heat"

@export var rifle: Rifle
@export var heat: HeatGauge
@export var player: Player
@export var hands: HeldModel
@export var gun: HeldModel ## Sits in the hands, and has moves of its own.

var _home: Vector3
var _sway := Vector2.ZERO
var _last_way := Basis.IDENTITY
var _stride := 0.0
var _dip := Spring.new(11.0)

@onready var _heat_light: BaseMaterial3D = gun.surface(HEAT_MATERIAL)
@onready var _muzzle: Node3D = $Muzzle
@onready var _flash: Effect = $Muzzle/Flash


func _ready() -> void:
	_home = position
	_heat_light.emission_enabled = true
	rifle.fired.connect(_on_fired)
	heat.overheated.connect(func() -> void: _play("vent"))
	heat.changed.connect(_on_heat)
	player.gravity_switched.connect(func(_target: GravityTarget) -> void: _play("switch"))
	player.landed.connect(func(speed: float) -> void: _dip.push(-clampf(speed * 0.05, 0.1, 1.0)))
	raise()


func raise() -> void:
	_move("raise")


## Where the muzzle appears to be in the world, which is drawn with a wider view than the rifle.
func muzzle() -> Vector3:
	return HeldModel.seen_by(get_viewport().get_camera_3d(), _muzzle.global_position)


func _process(delta: float) -> void:
	var calm := 0.35 if Settings.value(&"calm_camera") else 1.0
	# The hands lag behind the view.
	var turn := (_last_way.inverse() * global_basis.orthonormalized()).get_euler()
	_last_way = global_basis.orthonormalized()
	_sway = (_sway + Vector2(turn.y, turn.x) * 0.5).limit_length(0.09) * exp(-9.0 * delta)
	# They bob with each stride and dip on landing.
	var pace := player.velocity.slide(player.up_direction).length() if player.is_on_floor() else 0.0
	_stride += pace * delta * 1.35
	var bob := Vector3(cos(_stride) * 0.006, -absf(sin(_stride)) * 0.008, 0) * minf(1.0, pace / 6.0)
	var dip := _dip.step(delta)
	position = _home + (bob + Vector3(_sway.x * 0.25, dip * 0.25 - _sway.y * 0.25, 0)) * calm
	rotation = Vector3(-_sway.y + dip * 0.5, -_sway.x, _sway.x * 0.8) * calm


func _play(move: StringName) -> void:
	if not hands.is_playing("vent"):
		_move(move)


func _move(move: StringName) -> void:
	hands.play(move)
	gun.play(move)


func _on_fired(_end: Vector3, _normal: Vector3, _struck: Hurtbox) -> void:
	if not heat.is_locked():
		_play("fire")
	_flash.global_position = muzzle()
	_flash.play()


func _on_heat(now: float) -> void:
	_heat_light.emission_energy_multiplier = now * now * 5.0
