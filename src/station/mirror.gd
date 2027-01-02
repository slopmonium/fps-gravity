@tool
class_name Mirror
extends ReflectionProbe
## Takes one picture of a room from its clear spot, as soon as the room is seen. Glass and other shiny things
## inside reflect it. On computers everything does, where it can't reflect what is on the screen.

const MARGIN := 0.6 ## How far walls may reach out of the room.
const SHOWN_LAYER := 8 ## The visual layer of what else is in the picture: doors, and lamps that shine on the room.
const SHINY_LAYER := 16 ## The visual layer of what always reflects it.
const EVERYTHING := 0xFFFFF


static func for_room(room: Room) -> Mirror:
	var mirror := Mirror.new()
	var extent := room.high - room.low
	mirror.position = (room.low + room.high) * 0.5
	mirror.origin_offset = room.clear_spot - mirror.position
	mirror.size = extent + Vector3.ONE * MARGIN
	mirror.max_distance = extent.length()
	mirror.box_projection = true
	mirror.interior = true
	mirror.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
	mirror.blend_distance = 0.4
	mirror.cull_mask = Room.LOOKS_LAYER | SHOWN_LAYER
	mirror.reflection_mask = SHINY_LAYER
	return mirror


## Takes a new picture for a room with other light. Phones only have the time to reflect it on shiny things.
## Walls with baked light have a picture from Blender instead.
func look_again(on_everything: bool) -> void:
	reflection_mask = EVERYTHING if on_everything else SHINY_LAYER
	update_mode = UPDATE_ONCE
