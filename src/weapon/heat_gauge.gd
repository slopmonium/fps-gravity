class_name HeatGauge
extends Node
## How hot a weapon is. Too much heat locks it until it has cooled.

signal changed(heat: float)
signal overheated
signal recovered

@export var per_shot := 0.042
@export var cooling := 0.5 ## Per second.
@export var delay := 0.3 ## Seconds after a shot before it cools.
@export var lock_time := 1.5

var heat := 0.0 ## From 0 to 1.

var _wait := 0.0
var _locked := 0.0


func _physics_process(delta: float) -> void:
	if _locked > 0.0:
		_locked -= delta
		_set_heat(maxf(0.0, _locked / lock_time))
		if _locked <= 0.0:
			recovered.emit()
	elif _wait > 0.0:
		_wait -= delta
	elif heat > 0.0:
		_set_heat(maxf(0.0, heat - cooling * delta))


func is_locked() -> bool:
	return _locked > 0.0


func add_shot() -> void:
	_wait = delay
	_set_heat(minf(1.0, heat + per_shot))
	if heat >= 1.0:
		_locked = lock_time
		overheated.emit()


func reset() -> void:
	_wait = 0.0
	_locked = 0.0
	_set_heat(0.0)


func _set_heat(value: float) -> void:
	heat = value
	changed.emit(heat)
