class_name CreditsScreen
extends Screen
## Shows who made what.

@export_file("*.txt") var source := "res://data/credits.txt"

@onready var _text: RichTextLabel = find_child("Text")


func _ready() -> void:
	super()
	_text.text = FileAccess.get_file_as_string(source)
	_text.meta_clicked.connect(func(address: Variant) -> void: OS.shell_open(str(address)))
