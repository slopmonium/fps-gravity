class_name Sound
extends Resource
## One sound, perhaps in several takes, and how to play it.

@export var takes: Array[AudioStream] = []
@export_range(-40.0, 12.0) var volume := 0.0 ## dB
@export_range(0.0, 0.5) var variation := 0.05 ## How much the pitch may differ, as a share.
@export var reach := 45.0 ## Metres at which it can no longer be heard, if it has a place.


func take() -> AudioStream:
	return takes.pick_random()


func pitch() -> float:
	return randf_range(1.0 - variation, 1.0 + variation)
