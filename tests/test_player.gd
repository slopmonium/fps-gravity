extends TestCase

const PLAYER := preload("res://src/player/player.tscn")


func _player(at: Vector3) -> Player:
	var player: Player = PLAYER.instantiate()
	add_child(player)
	player.place(Transform3D(Basis.IDENTITY, at))
	return player


func test_stands_on_the_floor() -> void:
	box_room()
	var player := _player(Vector3(0, 2, 0))
	await physics(60)
	check(player.is_on_floor(), "on the floor")
	near(player.global_position.y, 0.9, "height", 0.05)


func test_walks_at_full_speed() -> void:
	box_room()
	var player := _player(Vector3(0, 0.95, 8))
	await physics(10)
	player.intent.move = Vector2(0, 1)
	await physics(30)
	near(player.velocity.length(), player.locomotion.speed, "speed", 0.3)
	check(player.global_position.z < 6.0, "went ahead")


func test_falls_to_the_wall_ahead_and_looks_level() -> void:
	box_room()
	var player := _player(Vector3(0, 0.95, 0))
	await physics(10)
	player.intent.look(Vector2(0, 0.3))
	await physics(2)
	player.intent.switch_gravity()
	await physics(90)
	check(player.is_on_floor(), "landed")
	near(player.global_position.z, -9.1, "stands on the wall", 0.05)
	near(player.global_basis.y, Vector3.BACK, "up")
	near(-player.view.global_basis.z, Vector3.UP, "looks along the wall", 0.03)


func test_falls_to_the_ceiling() -> void:
	box_room()
	var player := _player(Vector3(0, 0.95, 0))
	await physics(10)
	player.intent.look(Vector2(0, 1.5))
	await physics(2)
	player.intent.switch_gravity()
	await physics(120)
	near(player.global_position.y, 19.1, "stands on the ceiling", 0.05)
	near(-player.view.global_basis.z, Vector3.FORWARD, "still looks the same way", 0.03)


func test_switches_next_to_a_wall_without_leaving_the_room() -> void:
	box_room()
	var player := _player(Vector3(9.55, 0.95, 9.55))
	await physics(10)
	for turn: float in [0.0, PI / 2, PI, PI / 2, -PI / 2, PI]:
		player.intent.look(Vector2(turn, 0.4))
		await physics(2)
		player.intent.switch_gravity()
		await physics(100)
		var at := player.global_position
		check(absf(at.x) < 10 and absf(at.z) < 10 and at.y > 0 and at.y < 20, "inside after a switch: %s" % at)
		check(player.is_on_floor(), "landed")


func test_walks_around_a_cylinder() -> void:
	box_room()
	cylinder(Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 10, 0)), 1.5, 20.0)
	var player := _player(Vector3(0, 0.95, 0))
	await physics(10)
	player.intent.look(Vector2(0, 1.5))
	await physics(2)
	player.intent.switch_gravity()
	await physics(100)
	check(player.is_on_floor(), "landed on the tube")
	player.intent.look(Vector2(PI / 2, 0))
	player.intent.move = Vector2(0, 1)
	var sides := {}
	for i in 150:
		await physics(1)
		var out := player.global_position - Vector3(0, 10, player.global_position.z)
		near(out.length(), 2.4, "distance to the axis", 0.15)
		sides[Vector2(out.x, out.y).snapped(Vector2(2, 2))] = true
	check(sides.size() >= 4, "went all the way around")


func test_jump_comes_back_down() -> void:
	box_room()
	var player := _player(Vector3(0, 0.95, 0))
	await physics(10)
	player.intent.jump()
	await physics(12)
	check(player.global_position.y > 1.8, "in the air")
	await physics(60)
	check(player.is_on_floor(), "back on the floor")
