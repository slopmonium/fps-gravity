class_name StationView
extends Node
## Hides the rooms that cannot be seen from where the camera is, which saves most of the drawing.

@export var station: Station


func _process(_delta: float) -> void:
	var place := get_viewport().get_camera_3d().global_position
	var seen: Dictionary[Room, bool] = {}
	for i in station.rooms.size():
		var room := station.rooms[i]
		var corridor := station.corridors[i]
		var after := station.rooms[station.next(i)]
		var open := not station.doors[i].is_closed()
		# A corridor has a door at its start and none at its end.
		if room.has_place(place, 0.3):
			seen[room] = true
			if open:
				seen[corridor] = true
				seen[after] = true
		if after.has_place(place, 0.3):
			seen[corridor] = true
			if open:
				seen[room] = true
		if corridor.has_place(place, 0.3):
			seen[corridor] = true
			seen[after] = true
			if open:
				seen[room] = true
	if seen.is_empty():
		return # Outside: leave things as they are until the camera is back.
	for area: Room in station.rooms + station.corridors:
		area.visible = seen.has(area)
	for i in station.doors.size():
		station.doors[i].visible = station.rooms[i].visible or station.corridors[i].visible
