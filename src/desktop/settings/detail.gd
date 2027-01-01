@abstract
class_name Detail
extends Node
## One choice between better looks and more speed. It follows the setting called `key`.

@export var key: StringName


func _ready() -> void:
	Settings.changed.connect(func(which: StringName) -> void:
		if which == key:
			_use(Settings.value(key)))
	_use(Settings.value(key))


## Level 0 is the fastest.
@abstract func _use(level: int) -> void
