class_name PresetFollower
extends Node
## Sets all details when the quality changes.


func _ready() -> void:
	Settings.changed.connect(func(key: StringName) -> void:
		if key == &"quality":
			GraphicsPresets.apply(Settings.value(key)))
