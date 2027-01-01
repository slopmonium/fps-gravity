class_name Banner
extends VBoxContainer
## Big words for a moment, with a smaller line below.

@onready var _title: Label = $Title
@onready var _text: Label = $Text

var _tween: Tween


func _ready() -> void:
	modulate.a = 0.0


func tell(title: String, text := "", time := 3.0) -> void:
	_title.text = title
	_title.visible = title != ""
	_text.text = text
	_text.visible = text != ""
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(self, "modulate:a", 1.0, 0.15)
	_tween.tween_interval(time)
	_tween.tween_property(self, "modulate:a", 0.0, 0.5)


func hush() -> void:
	if _tween:
		_tween.kill()
	modulate.a = 0.0
