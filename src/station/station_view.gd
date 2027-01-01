class_name StationView
extends Node
## Finds the rooms that can be seen from where the camera is. Hiding the others saves most of the drawing.

signal changed(seen: Array[Room])

@export var station: Station
@export var keeps_all := false: ## Whether rooms out of sight stay there, for light to bounce off them.
	set(value):
		keeps_all = value
		_seen.clear() # So that all is looked at again.

var _seen: Array[Room] = []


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
	if seen.keys() != _seen:
		_seen = seen.keys()
		_show()
		changed.emit(_seen)


func _show() -> void:
	for room: Room in station.rooms + station.corridors:
		room.visible = keeps_all or _seen.has(room)
		room.set_unseen(not _seen.has(room))
	for i in station.doors.size():
		station.doors[i].visible = _seen.has(station.rooms[i]) or _seen.has(station.corridors[i])
