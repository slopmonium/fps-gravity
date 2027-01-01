class_name QuitButton
extends Button
## Ends the game. Web pages are closed in other ways.


func _ready() -> void:
	visible = OS.has_feature("pc")
