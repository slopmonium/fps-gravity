class_name SettingChoice
extends HBoxContainer
## A setting with a few values to choose from, side by side.

const WIDTH := 110.0

@export var key: StringName
@export var title := ""
@export var names: PackedStringArray = []
@export var values: Array = [] ## In the order of `names`. Empty for 0, 1, 2 and so on.
@export var is_detail := false ## Whether choosing one means that the game no longer chooses the quality.
@export var needs: StringName ## Nothing can be chosen while this other setting is 0.

var _buttons: Array[Button] = []


func _ready() -> void:
	($Name as Label).text = title
	var group := ButtonGroup.new()
	for i in names.size():
		var button := Button.new()
		button.text = names[i]
		button.custom_minimum_size.x = WIDTH
		button.toggle_mode = true
		button.button_group = group
		button.add_theme_font_size_override(&"font_size", 20)
		button.pressed.connect(_choose.bind(_value(i)))
		$Choices.add_child(button)
		_buttons.append(button)
	Settings.changed.connect(func(_which: StringName) -> void: _show())
	_show()


func _value(i: int) -> Variant:
	return i if values.is_empty() else values[i]


func _choose(what: Variant) -> void:
	if is_detail:
		Settings.set_value(&"auto_quality", false)
	Settings.set_value(key, what)


func _show() -> void:
	for i in _buttons.size():
		_buttons[i].set_pressed_no_signal(Settings.value(key) == _value(i))
		_buttons[i].disabled = needs != &"" and Settings.value(needs) == 0
