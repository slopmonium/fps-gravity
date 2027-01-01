class_name PresetRow
extends QualityRow
## The graphics quality on computers, where each detail can also be chosen on its own.


func _choose(what: String) -> void:
	super(what)
	GraphicsPresets.apply(Settings.value(&"quality"))


func _show() -> void:
	super()
	if not Settings.value(&"auto_quality") and not GraphicsPresets.fits(Settings.value(&"quality")):
		for button: Button in _choices.get_children():
			button.set_pressed_no_signal(false)
