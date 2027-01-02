extends RefCounted
## Stores what a bake of a room gives the game, next to the room:
##
##     <room>_light.webp       all light on its surfaces. Every version of the game can load it, and it is small
##     <room>_probes.lmbake    all light in its air, for robots and the rifle
##     <room>_bounced.lmbake   and .exr: bounced light alone, on surfaces and in the air, for computers

const LitRoom := preload("res://art/tools/light/lit_room.gd")

const BRIGHTEST := 4.0 ## Light above this is cut off. The shader in src/station/shaders/baked.gdshaderinc has it too.

const WALL := 0.5 ## Metres. Doors hang in walls, just outside the room, and need its light too.

var _room_path: String
var _path: String
var _what: LitRoom.Light
var _room: LitRoom


func _init(path: String, room: LitRoom, what: LitRoom.Light) -> void:
	_room_path = path
	_what = what
	_path = path + ("_probes" if what == LitRoom.Light.ALL else "_bounced")
	_room = room


## The editor only bakes into data that is in a file already.
func prepare() -> void:
	var file := _path + ".lmbake"
	ResourceSaver.save(LightmapGIData.new(), file)
	_room.gi.light_data = ResourceLoader.load(file, "", ResourceLoader.CACHE_MODE_REPLACE)


## Call it once the bake is done.
func keep() -> void:
	var data := _room.gi.light_data
	var user: Array = data.get("user_data") # Path, place in the picture, layer and part of the surface.
	if user.is_empty():
		push_error("Nothing was baked for %s." % _path)
		return
	if _what == LitRoom.Light.ALL:
		_keep_picture(data, user[1])
		data.lightmap_textures = []
		data.clear_users()
	elif _room.stickers:
		data.add_user(_room.gi.get_path_to(_room.stickers), user[1], user[2], user[3])
	_keep_inside(data)
	ResourceSaver.save(data, _path + ".lmbake", ResourceSaver.FLAG_COMPRESS)


## Godot takes what can be seen through windows for a part of the room, and would mix its darkness into other rooms.
func _keep_inside(data: LightmapGIData) -> void:
	var probes: Dictionary = data.get("probe_data")
	probes.bounds = _room.space.grow(WALL)
	data.set("probe_data", probes)


## Turns the large picture that the game can't load on phones into a small one.
func _keep_picture(data: LightmapGIData, place: Rect2) -> void:
	var large := data.lightmap_textures[0].resource_path
	var picture := Image.load_from_file(large)
	var whole := Vector2(picture.get_size())
	picture = picture.get_region(Rect2i(place.position * whole, place.size * whole))
	picture.convert(Image.FORMAT_RGBF)
	var light := picture.get_data().to_float32_array()
	var shades := PackedByteArray()
	shades.resize(light.size())
	# A little noise hides the steps between the 256 shades that a picture can have.
	var noise := RandomNumberGenerator.new()
	for i in range(0, light.size(), 3):
		var shift := noise.randf()
		for c in range(i, i + 3):
			if light[c] > 0.0:
				shades[c] = clampi(int(sqrt(light[c] / BRIGHTEST) * 255.0 + shift), 0, 255)
	Image.create_from_data(picture.get_width(), picture.get_height(), false, Image.FORMAT_RGB8, shades) \
			.save_webp(_room_path + "_light.webp")
	for file: String in [large, large + ".import"]:
		DirAccess.remove_absolute(file)
