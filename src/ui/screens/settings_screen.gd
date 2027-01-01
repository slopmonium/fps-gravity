class_name SettingsScreen
extends Screen
## Lets the player change the settings, and keeps them when it closes.


func close() -> void:
	super()
	Settings.write()
