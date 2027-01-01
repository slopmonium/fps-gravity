class_name PlayerSounds
extends Node
## What the player hears of their own body and rifle.

@export var speakers: Speakers
@export var player: Player
@export var rifle: Rifle
@export var heat: HeatGauge
@export var shield: Shield
@export var health: Health
@export var footsteps: Footsteps


func _ready() -> void:
	rifle.fired.connect(_on_fired)
	heat.overheated.connect(speakers.play.bind(&"vent"))
	heat.recovered.connect(speakers.play.bind(&"vent_done"))
	player.gravity_switched.connect(func(_target: GravityTarget) -> void: speakers.play(&"gravity"))
	player.gravity_refused.connect(speakers.play.bind(&"refused"))
	player.jumped.connect(speakers.play.bind(&"jump"))
	player.landed.connect(func(speed: float) -> void: speakers.play(&"land", clampf(speed - 16.0, -14.0, 3.0)))
	footsteps.stepped.connect(speakers.play.bind(&"step"))
	shield.broke.connect(speakers.play.bind(&"shield_broke"))
	shield.recharging.connect(speakers.play.bind(&"shield_back"))
	player.armour.struck.connect(_on_struck)
	health.hurt.connect(func(_amount: float) -> void: speakers.play(&"hurt"))
	health.died.connect(speakers.play.bind(&"died"))


func _on_fired(_end: Vector3, _normal: Vector3, struck: Hurtbox) -> void:
	speakers.play(&"rifle")
	if struck:
		speakers.play(&"hit_weak" if struck.is_weak_spot() else &"hit")


func _on_struck(_hit: Hit) -> void:
	if shield.current > 0.0:
		speakers.play(&"shield_hit")
