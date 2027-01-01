extends Node
## The player's choices, kept between visits. Autoloaded as `Settings`.
## Whoever depends on a setting reads it here and listens to `changed`.

signal changed(key: StringName)

enum Quality { LOW, MEDIUM, HIGH }

const PATH := "user://settings.cfg"

var _values: Dictionary[StringName, Variant] = {
	&"mouse_speed": 1.0,
	&"touch_speed": 1.0,
	&"invert_y": false,
	&"field_of_view": 80.0,
	&"sound_volume": 0.8,
	&"music_volume": 0.6,
	&"quality": Quality.MEDIUM if OS.has_feature("web_android") or OS.has_feature("web_ios") else Quality.HIGH,
	&"auto_quality": true,
	&"calm_camera": false,
}


func _ready() -> void:
	var file := ConfigFile.new()
	if file.load(PATH) != OK:
		return
	for key in _values:
		_values[key] = file.get_value("settings", key, _values[key])


func value(key: StringName) -> Variant:
	return _values[key]


func set_value(key: StringName, to: Variant) -> void:
	if _values[key] == to:
		return
	_values[key] = to
	changed.emit(key)


func write() -> void:
	var file := ConfigFile.new()
	for key in _values:
		file.set_value("settings", key, _values[key])
	file.save(PATH)
