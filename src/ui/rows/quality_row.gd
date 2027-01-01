class_name QualityRow
extends HBoxContainer
## The graphics quality. Choosing one turns the automatic choice off.

const AUTO := "Auto"

@onready var _choices: HBoxContainer = $Choices


func _ready() -> void:
	for button: Button in _choices.get_children():
		button.pressed.connect(_choose.bind(String(button.name)))
	Settings.changed.connect(func(_which: StringName) -> void: _show())
	_show()


func _choose(what: String) -> void:
	Settings.set_value(&"auto_quality", what == AUTO)
	if what != AUTO:
		Settings.set_value(&"quality", Settings.Quality[what.to_upper()])


func _show() -> void:
	var chosen: String = AUTO if Settings.value(&"auto_quality") \
			else (Settings.Quality.find_key(Settings.value(&"quality")) as String).capitalize()
	for button: Button in _choices.get_children():
		button.set_pressed_no_signal(button.name == chosen)
