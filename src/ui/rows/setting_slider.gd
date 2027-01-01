class_name SettingSlider
extends HBoxContainer
## A number that can be dragged.

@export var key: StringName
@export var format := "%d %%"
@export var shown_as := 100.0 ## What 1 is shown as.

@onready var _slider: HSlider = $Slider
@onready var _value: Label = $Value


func _ready() -> void:
	_slider.set_value_no_signal(Settings.value(key))
	_slider.value_changed.connect(func(to: float) -> void: Settings.set_value(key, to))
	Settings.changed.connect(func(which: StringName) -> void:
		if which == key:
			_show())
	_show()


func _show() -> void:
	_slider.set_value_no_signal(Settings.value(key))
	_value.text = format % roundi(Settings.value(key) * shown_as)
