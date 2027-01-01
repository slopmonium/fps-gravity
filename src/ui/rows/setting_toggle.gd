class_name SettingToggle
extends HBoxContainer
## Something that is on or off.

@export var key: StringName

@onready var _button: Button = $Switch


func _ready() -> void:
	_button.pressed.connect(func() -> void: Settings.set_value(key, not Settings.value(key)))
	Settings.changed.connect(func(which: StringName) -> void:
		if which == key:
			_show())
	_show()


func _show() -> void:
	_button.text = "On" if Settings.value(key) else "Off"
