class_name MenuSounds
extends Node
## Clicks for all buttons of the menus.

@export var speakers: Speakers
@export var menus: Control


func _ready() -> void:
	for button: BaseButton in menus.find_children("*", "BaseButton", true, false):
		button.pressed.connect(speakers.play.bind(&"menu_press"))
		button.mouse_entered.connect(func() -> void:
			if not button.disabled:
				speakers.play(&"menu_move"))
