extends TestCase
## What only computers get.

var main: Node
var stage: Stage
var desktop: Desktop


func _open() -> void:
	GraphicsPresets.apply(Settings.Quality.HIGH) # Whatever was chosen on this computer.
	main = load("res://src/main.tscn").instantiate()
	add_child(main)
	stage = main.get_node("Stage")
	desktop = main.find_children("*", "Desktop", false, false)[0]
	await physics(3)


func _lamps_of(room: Room) -> RoomLamps:
	for lamps: RoomLamps in desktop.find_children("*", "RoomLamps", true, false):
		if lamps.global_transform.is_equal_approx(room.global_transform):
			return lamps
	return null


func _shown(pool: String) -> int:
	return desktop.get_node("Effects/" + pool).get_children().filter(func(one: Effect) -> bool: return one.visible).size()


func test_presets_set_every_detail() -> void:
	var before := Settings.value(&"quality") as int
	for quality: int in GraphicsPresets.LEVELS:
		GraphicsPresets.apply(quality)
		check(GraphicsPresets.fits(quality), "details fit quality %d" % quality)
	Settings.set_value(&"shadows", 0)
	check(not GraphicsPresets.fits(Settings.Quality.ULTRA), "one other detail is noticed")
	GraphicsPresets.apply(before)


func test_every_room_has_its_lamps() -> void:
	await _open()
	for room: Room in stage.station.rooms + stage.station.corridors:
		var lamps := _lamps_of(room)
		check(lamps != null and lamps.count() > 0, "%s has lamps" % room.name)
		for lamp: AreaLight3D in lamps.get_children():
			check(room.has_place(lamp.global_position, 0.5), "a lamp of %s is inside" % room.name)


func test_light_bounces_off_walls() -> void:
	await _open()
	for room: Room in stage.station.rooms + stage.station.corridors:
		var data := room.light.light_data
		check(data != null and not data.lightmap_textures.is_empty(), "bounced light of %s is baked" % room.name)
		if data:
			for index in data.get_user_count():
				check(room.light.get_node_or_null(data.get_user_path(index)) is MeshInstance3D, "%s has what was lit" % room.name)
			check(data.get_user_count() == (2 if room.has_node("Stickers") else 1), "all surfaces of %s are lit" % room.name)


func test_only_rooms_in_sight_are_lit() -> void:
	await _open()
	stage.show_game()
	for index in stage.station.rooms.size():
		stage.put_player_in_room(index)
		await physics(3)
		for other in stage.station.rooms.size():
			var room := stage.station.rooms[other]
			check(_lamps_of(room).visible == (other == index), "lamps of room %d while in room %d" % [other, index])


func test_baked_light_can_be_chosen_while_playing() -> void:
	await _open()
	var light: StationLight = desktop.get_node("Light")
	var baked := stage.world.environment
	light.use_lamps(false)
	await physics(3)
	check(not light.visible and stage.world.environment != light.look, "the lamps are off")
	check(stage.station.rooms.filter(func(room: Room) -> bool: return room.visible).size() < 5, "rooms out of sight are hidden")
	light.use_lamps(true)
	await physics(3)
	check(light.visible and stage.world.environment == light.look, "the lamps are on")
	check(baked == light.look, "they were on at first")


func test_shots_leave_marks_on_walls_only() -> void:
	await _open()
	stage.show_game()
	stage.put_player_in_room(0)
	await physics(3)
	var marks := _shown("Marks")
	var at := stage.player.global_position
	stage.rifle.fired.emit(at, Vector3.UP, null)
	stage.rifle.fired.emit(at, Vector3.UP, stage.player.armour.boxes[0])
	stage.rifle.fired.emit(at, Vector3.ZERO, null)
	check(_shown("Hits") >= 2, "sparks for both hits: %d" % _shown("Hits"))
	check(_shown("Marks") == marks + 1, "a mark on the wall only: %d" % (_shown("Marks") - marks))


func test_bolts_carry_lamps() -> void:
	await _open()
	stage.show_game()
	stage.put_player_in_room(0)
	await physics(3)
	var lamps := desktop.get_node("Effects/BoltLights").get_children()
	for i in lamps.size() + 3:
		stage.bolts.fire(stage.player.view.global_position, stage.player.view.global_basis.z * (0.5 + i * 0.1), 0.0)
	await physics(3)
	check(lamps.all(func(lamp: Node3D) -> bool: return lamp.visible), "every lamp follows a bolt")
	stage.bolts.clear()
	await physics(3)
	check(not lamps.any(func(lamp: Node3D) -> bool: return lamp.visible), "no bolts, no light")
