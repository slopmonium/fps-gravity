extends TestCase

const STATION := preload("res://src/station/station.tscn")


func _station() -> Station:
	var station: Station = STATION.instantiate()
	add_child(station)
	return station


func test_rooms_have_all_they_need() -> void:
	var station := _station()
	check(station.rooms.size() == 5 and station.corridors.size() == 5 and station.doors.size() == 5, "a ring of five")
	for room in station.rooms:
		for what: String in ["player", "drone", "walker", "turret", "pickup"]:
			check(not room.spawn_points(what).is_empty(), "%s has a place for a %s" % [room.name, what])
	check(station.rooms[4].spawn_points("warden").size() == 1, "the warden has a place")


func test_things_stand_on_a_surface_and_inside() -> void:
	var station := _station()
	await physics(3)
	var space := station.get_world_3d().direct_space_state
	for room in station.rooms:
		for what: String in ["player", "walker", "turret", "pickup"]:
			for point in room.spawn_points(what):
				var up := point.global_basis.y
				var at := point.global_position
				var ray := PhysicsRayQueryParameters3D.create(at + up * 0.6, at - up * 0.3, Layers.STRUCTURE)
				var hit := space.intersect_ray(ray)
				var name_ := "%s in %s at %s" % [point.name, room.name, room.to_local(at)]
				check(not hit.is_empty(), "%s stands on something" % name_)
				if hit:
					check(hit.normal.dot(up) > 0.99, "%s stands upright" % name_)
				check(room.has_place(at + up), "%s is inside" % name_)
				var ball := PhysicsShapeQueryParameters3D.new()
				ball.shape = SphereShape3D.new()
				ball.shape.radius = 0.38
				ball.transform.origin = at + up * 0.6
				ball.collision_mask = Layers.SOLID
				check(space.intersect_shape(ball, 1).is_empty(), "%s has room" % name_)
		for point in room.spawn_points("drone"):
			var ball := PhysicsShapeQueryParameters3D.new()
			ball.shape = SphereShape3D.new()
			ball.shape.radius = 0.6
			ball.transform.origin = point.global_position
			ball.collision_mask = Layers.SOLID
			check(space.intersect_shape(ball, 1).is_empty(), "%s in %s at %s has room" % [point.name, room.name, room.to_local(point.global_position)])


func test_rooms_are_closed() -> void:
	seed(1)
	# From inside, every way out has to hit the structure, or one could fall into space.
	var station := _station()
	await physics(3)
	var space := station.get_world_3d().direct_space_state
	for area: Room in station.rooms + station.corridors:
		for start in [area.middle() + Vector3(5, 1, 3) if area in station.rooms else area.middle(), area.middle() - Vector3(5, 2, 4) if area in station.rooms else area.middle()]:
			for i in 400:
				var way := Vector3(randfn(0, 1), randfn(0, 1), randfn(0, 1)).normalized()
				var hit := space.intersect_ray(PhysicsRayQueryParameters3D.create(start, start + way * 300.0, Layers.GRAVITY))
				check(not hit.is_empty(), "%s is open towards %s" % [area.name, way])
				if hit:
					check(station.has_place(hit.position), "%s leaks to %s" % [area.name, hit.position])


func test_cylinders_can_be_held() -> void:
	var station := _station()
	var counts := station.rooms.map(func(room: Room) -> int: return room.find_children("*", "GravityCylinder", true, false).size())
	check(counts == [0, 1, 5, 5, 3], "cylinders per room: %s" % [counts])


func test_every_room_has_baked_light() -> void:
	var station := _station()
	for room: Room in station.rooms + station.corridors:
		var data := room.light.light_data
		check(data != null, "%s has light in its air" % room.name)
		if data:
			check(data.get_user_count() == 0, "%s takes light on its walls from a picture" % room.name)


func test_things_that_move_take_light_from_the_air() -> void:
	for model: String in ["drone.glb", "walker.glb", "turret.glb", "warden.glb", "door.glb", "pickup.glb", "rifle.gltf", "hands.gltf"]:
		var scene := (load("res://assets/models/" + model) as PackedScene).instantiate()
		for mesh: MeshInstance3D in scene.find_children("*", "MeshInstance3D", true, false):
			check(mesh.gi_mode == GeometryInstance3D.GI_MODE_DYNAMIC, "%s of %s does" % [mesh.name, model])
		scene.free()


func test_light_of_rooms_reaches_their_doors() -> void:
	var station := _station()
	await physics(1)
	for door in station.doors:
		for mesh: MeshInstance3D in door.find_children("*", "MeshInstance3D", true, false):
			var middle := mesh.global_transform * mesh.get_aabb().get_center()
			check(station.rooms.any(_is_lit_by.bind(middle)), "a room lights %s of %s" % [mesh.name, door.name])


func _is_lit_by(room: Room, place: Vector3) -> bool:
	var probes: Dictionary = room.light.light_data.get("probe_data")
	return (probes.bounds as AABB).has_point(room.light.to_local(place))


func test_mirrors_look_from_the_open() -> void:
	var station := _station()
	await physics(3)
	var space := station.get_world_3d().direct_space_state
	for room: Room in station.rooms + station.corridors:
		var ball := PhysicsShapeQueryParameters3D.new()
		ball.shape = SphereShape3D.new()
		ball.shape.radius = 1.0
		ball.transform.origin = room.to_global(room.clear_spot)
		ball.collision_mask = Layers.SOLID
		check(room.has_place(ball.transform.origin), "the mirror of %s is inside" % room.name)
		check(space.intersect_shape(ball, 1).is_empty(), "nothing is around the mirror of %s" % room.name)
