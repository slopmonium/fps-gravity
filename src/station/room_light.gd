@tool
class_name RoomLight
extends LightmapGI
## The light in the air of a room, which falls on robots, doors and the rifle. Godot baked it, see art/tools/light.
## The light on walls is a picture that `RoomSkin` lays on them, as Godot's own are too large for the web.

const ALL := "_probes" ## All the light there is.

@export var files := "" ## Where the room's files are, without "_probes.lmbake".


func _ready() -> void:
	if Engine.is_editor_hint() and not is_inside_tree():
		return
	take(ALL)


## Takes another bake of this room. New rooms have none yet.
func take(bake: String) -> void:
	var file := files + bake + ".lmbake"
	# A file of this project.
	# godot-ci: keep none
	light_data = load(file) if ResourceLoader.exists(file) else null
