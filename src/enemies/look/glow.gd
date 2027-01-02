class_name Glow
extends Node
## Says with a robot's lights what it is up to: they grow brighter before a shot, and flicker when it is badly damaged.

const CHARGED := 2.6

@export var model: Node3D

var _lights: RobotLights
var _charge := 0.0 ## 0 to 1.
var _charging := 0.0 ## How much of it comes in each second.
var _failing := false
var _flicker := 1.0
var _flicker_wait := 0.0


func _ready() -> void:
	_lights = RobotLights.new(model)


## A shot or a leap comes in `time` seconds.
func charge(time: float) -> void:
	_charging = 1.0 / time


func discharge(_muzzle: Node3D) -> void:
	_charging = 0.0
	_charge = 0.7


func flicker() -> void:
	_failing = true


func _process(delta: float) -> void:
	if _charging > 0.0:
		_charge += _charging * delta
		if _charge > 1.2: # Whatever it was, it is over.
			_charging = 0.0
	else:
		_charge *= exp(-6.0 * delta)
	if _failing:
		_flicker_wait -= delta
		if _flicker_wait <= 0.0:
			_flicker = randf_range(0.05, 1.1)
			_flicker_wait = randf_range(0.03, 0.22)
	_lights.shine(lerpf(1.0, CHARGED, minf(_charge * _charge, 1.0)) * _flicker)
