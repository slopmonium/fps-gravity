class_name Mirrors
extends Node3D
## Takes a picture of each room from its middle. Shiny things reflect it where they can't reflect
## what is on the screen.

const MARGIN := 0.6 ## How far walls may reach out of the room.


func put_into(station: Station) -> void:
	for room: Room in station.rooms + station.corridors:
		var probe := ReflectionProbe.new()
		var size := room.high - room.low
		probe.position = (room.low + room.high) * 0.5
		probe.origin_offset = room.clear_spot - probe.position
		probe.size = size + Vector3.ONE * MARGIN
		probe.box_projection = true
		probe.interior = true
		probe.ambient_mode = ReflectionProbe.AMBIENT_DISABLED
		probe.blend_distance = 0.4
		probe.max_distance = size.length()
		probe.cull_mask = Room.LOOKS_LAYER
		add_child(probe)
		probe.global_transform = room.global_transform * probe.transform
