class_name StationLamps
extends Node3D
## The lamps of all rooms and the sun. Only rooms that can be seen have theirs on.

var _rooms: Dictionary[Room, RoomLamps] = {}
var _with_shadows := 0

@onready var _sun: DirectionalLight3D = $Sun


func put_into(station: Station) -> void:
	for room: Room in station.rooms + station.corridors:
		# The file is next to the room's pictures.
		# godot-ci: keep none
		var file: JSON = load((room.get_node("Skin") as RoomSkin).pictures + "_lamps.json")
		_rooms[room] = RoomLamps.new(file.data.areas)
		_rooms[room].visible = false
		_rooms[room].cast_shadows(_with_shadows)
		add_child(_rooms[room])
		_rooms[room].global_transform = room.global_transform
		if file.data.sun:
			_take_sun(file.data.sun)


func light_only(rooms: Array[Room]) -> void:
	for room in _rooms:
		_rooms[room].visible = rooms.has(room)


func cast_shadows(lamps_per_room: int) -> void:
	_with_shadows = lamps_per_room
	for room in _rooms:
		_rooms[room].cast_shadows(lamps_per_room)


## All rooms have the same one, as it shines on the whole station.
func _take_sun(sun: Dictionary) -> void:
	_sun.basis = Basis(RoomLamps.turn_of(sun))
	_sun.light_color = RoomLamps.colour_of(sun)
	_sun.light_energy = sun.energy
