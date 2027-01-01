class_name Volumes
extends Node
## Keeps the audio buses as loud as the player wants them.

const BUSES: Dictionary[StringName, StringName] = {&"sound_volume": &"Sound", &"music_volume": &"Music"}


func _ready() -> void:
	Settings.changed.connect(_apply)
	for key in BUSES:
		_apply(key)


func _apply(key: StringName) -> void:
	if not BUSES.has(key):
		return
	var bus := AudioServer.get_bus_index(BUSES[key])
	AudioServer.set_bus_volume_linear(bus, Settings.value(key) ** 2)
	AudioServer.set_bus_mute(bus, Settings.value(key) <= 0.0)
