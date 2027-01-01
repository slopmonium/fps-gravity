class_name GeneralSettings
extends SettingsScreen
## The first settings menu. Computers have a second one for graphics, and need none for touch.


func _ready() -> void:
	super()
	var is_computer := OS.has_feature("pc")
	(find_child("Graphics") as Control).visible = is_computer
	(find_child("Quality") as Control).visible = not is_computer
	(find_child("TouchSpeed") as Control).visible = not is_computer or DisplayServer.is_touchscreen_available()
