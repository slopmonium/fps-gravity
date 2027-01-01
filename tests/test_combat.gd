extends TestCase

const PLAYER := preload("res://src/player/player.tscn")
const BOLTS := preload("res://src/combat/bolts.tscn")

var player: Player
var bolts: Bolts


func _fight(at := Vector3(0, 0.95, 0)) -> void:
	box_room()
	player = PLAYER.instantiate()
	add_child(player)
	player.place(Transform3D(Basis.IDENTITY, at))
	bolts = BOLTS.instantiate()
	add_child(bolts)


func _robot(kind: String, where: Transform3D) -> Robot:
	var robot: Robot = load("res://src/enemies/%s.tscn" % kind).instantiate()
	robot.enlist(player, bolts)
	add_child(robot)
	robot.global_transform = where
	return robot


func test_shield_takes_damage_before_health() -> void:
	_fight()
	player.armour.boxes[0].strike(Hit.new(80.0, Vector3.ZERO, Vector3.UP))
	near(player.shield.current, 0.0, "shield")
	near(player.health.current, 80.0, "health")


func test_shield_recharges_and_health_does_not() -> void:
	_fight()
	player.armour.boxes[0].strike(Hit.new(80.0, Vector3.ZERO, Vector3.UP))
	await physics(60 * 6)
	near(player.shield.current, player.shield.most, "shield")
	near(player.health.current, 80.0, "health")


func test_rifle_destroys_a_drone_and_overheats() -> void:
	_fight()
	var robot := _robot("drone", Transform3D(Basis.IDENTITY, Vector3(0, 1.67, -6)))
	var gone := [false]
	robot.destroyed.connect(func(_r: Robot) -> void: gone[0] = true)
	var rifle: Rifle = player.get_node("Rifle")
	var hot := [false]
	rifle.heat.overheated.connect(func() -> void: hot[0] = true)
	await physics(5)
	player.intent.firing = true
	await physics(45)
	check(gone[0], "the drone is destroyed")
	await physics(180)
	check(hot[0], "the rifle overheats in the end")


func test_bolts_hurt_the_player_but_stop_at_props() -> void:
	_fight()
	await physics(5)
	bolts.fire(Vector3(0, 1, -5), Vector3(0, 0, 20), 10.0)
	await physics(30)
	near(player.shield.current, 50.0, "one bolt hit")
	wall(Vector3(0, 1, -3), Vector3(3, 3, 0.5), Layers.PROPS)
	await physics(2)
	bolts.fire(Vector3(0, 1, -5), Vector3(0, 0, 20), 10.0)
	await physics(30)
	check(player.shield.current >= 50.0, "the crate stopped the other")


func test_bolts_point_the_way_they_fly() -> void:
	_fight()
	var size := bolts.multimesh.mesh.get_aabb().size
	var long := size.max_axis_index()
	check(size[long] > 2.0 * size[size.min_axis_index()], "a bolt is long")
	for way: Vector3 in [Vector3.FORWARD, Vector3.RIGHT, Vector3.UP, Vector3.DOWN, Vector3(1, -2, 3)]:
		var basis := Bolts._along(way * 20.0)
		near(absf(basis[long].dot(way.normalized())), 1.0, "its long side follows %s" % way)


func test_every_robot_attacks() -> void:
	for kind: String in ["drone", "walker", "turret", "warden"]:
		_fight()
		player.shield.recharge = 0.0
		_robot(kind, Transform3D(Basis.IDENTITY, Vector3(0, 2 if kind != "turret" else 0, -8)))
		await physics(60 * 8)
		check(player.shield.current < player.shield.most, "%s hurt the player" % kind)
		for child in get_children():
			child.free()


func test_walker_follows_the_player_to_the_ceiling() -> void:
	_fight()
	var walker := _robot("walker", Transform3D(Basis.IDENTITY, Vector3(3, 0.5, -5)))
	await physics(70)
	check(walker.is_on_floor(), "walks on the floor first")
	player.intent.look(Vector2(0, 1.5))
	await physics(2)
	player.intent.switch_gravity()
	await physics(60 * 7)
	check(walker.global_position.y > 17.0, "is on the ceiling, at %s" % walker.global_position)


func test_lead_meets_a_moving_target() -> void:
	var place := Lead.meet(Vector3.ZERO, Vector3(10, 0, 0), Vector3(0, 0, 5), 20.0)
	var time := place.length() / 20.0
	near(place, Vector3(10, 0, 5 * time), "same place at the same time", 0.1)
