class_name Wounds
extends Node3D
## Smoke and sparks from a robot that won't last much longer.

signal opened ## It is badly damaged from now on.

@export var health: Health
@export var below := 0.4 ## The part of its health that it has left by then.

@onready var _smoke: CPUParticles3D = $Smoke
@onready var _sparks: CPUParticles3D = $Sparks

var _wait := 0.0


func _ready() -> void:
	set_process(false)
	health.changed.connect(_on_changed)


func _on_changed(current: float, most: float) -> void:
	if current > most * below or is_processing():
		return
	set_process(true)
	_smoke.emitting = true
	opened.emit()


func _process(delta: float) -> void:
	# Smoke rises and sparks fall, as seen by the robot.
	_smoke.gravity = global_basis.y.normalized() * 1.6
	_sparks.gravity = global_basis.y.normalized() * -9.0
	_wait -= delta
	if _wait <= 0.0:
		_wait = randf_range(0.35, 1.1)
		_sparks.restart()
