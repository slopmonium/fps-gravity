class_name GraphicsPresets
## What each quality means on computers: a level for each detail. Details can also be chosen one by one.

const LEVELS: Dictionary[int, Dictionary] = {
	Settings.Quality.LOW: {&"room_light": 0, &"shadows": 0, &"reflections": 0, &"haze": 0, &"smooth_edges": 1},
	Settings.Quality.MEDIUM: {&"room_light": 1, &"shadows": 1, &"reflections": 1, &"haze": 1, &"smooth_edges": 1},
	Settings.Quality.HIGH: {&"room_light": 2, &"shadows": 2, &"reflections": 2, &"haze": 2, &"smooth_edges": 2},
	Settings.Quality.ULTRA: {&"room_light": 3, &"shadows": 3, &"reflections": 3, &"haze": 3, &"smooth_edges": 3},
}


static func apply(quality: int) -> void:
	for key: StringName in LEVELS[quality]:
		Settings.set_value(key, LEVELS[quality][key])


## Whether all details are still as the quality wants them.
static func fits(quality: int) -> bool:
	for key: StringName in LEVELS[quality]:
		if Settings.value(key) != LEVELS[quality][key]:
			return false
	return true
