extends TestCase


func test_flat_gravity_is_opposite_to_the_normal() -> void:
	near(FlatGravity.onto(Vector3.RIGHT).down_at(Vector3(5, 6, 7)), Vector3.LEFT, "down")


func test_cylinder_gravity_points_to_the_axis_all_around() -> void:
	var field := CylinderGravity.new(Vector3(1, 0, 1), Vector3.UP)
	near(field.down_at(Vector3(4, 9, 1)), Vector3.LEFT, "from the right")
	near(field.down_at(Vector3(1, -3, -5)), Vector3.BACK, "from the front")
	near(field.down_at(Vector3(1, 2, 1)).length(), 1.0, "on the axis")


func test_upright_rolls_about_facing_when_up_and_down_swap() -> void:
	var half := Upright.turned(Basis.IDENTITY, Vector3.DOWN, PI / 2, Vector3.FORWARD)
	near(-half.z, Vector3.FORWARD, "still looks ahead")
	near(half.y.dot(Vector3.UP), 0.0, "half way")


func test_upright_arrives() -> void:
	var righting := Upright.new()
	var basis := Basis.IDENTITY
	for i in 40:
		basis = righting.step(basis, Vector3.LEFT, Vector3.FORWARD, 1.0 / 60.0)
	near(basis.y, Vector3.LEFT, "up")


func test_aim_ignores_props_and_enemies() -> void:
	wall(Vector3(0, 0, -10), Vector3(10, 10, 1))
	wall(Vector3(0, 0, -5), Vector3(3, 3, 1), Layers.PROPS)
	wall(Vector3(0, 0, -3), Vector3(3, 3, 1), Layers.ENEMIES)
	await physics(2)
	var target := GravityAim.look(get_viewport().world_3d.direct_space_state, Vector3.ZERO, Vector3.FORWARD)
	check(target != null, "hits something")
	if target:
		near(target.point, Vector3(0, 0, -9.5), "point")
		near(target.field().down_at(Vector3.ZERO), Vector3.FORWARD, "falls towards the wall")


func test_aim_finds_cylinders() -> void:
	var tube := cylinder(Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 4, 0)), 1.0, 10.0)
	await physics(2)
	var target := GravityAim.look(get_viewport().world_3d.direct_space_state, Vector3.ZERO, Vector3.UP)
	check(target != null and target.cylinder == tube, "finds the tube")
	if target:
		near(target.field().down_at(Vector3(7, 4, 2)), Vector3.LEFT, "down is to the axis")


func test_switch_has_a_cooldown() -> void:
	var gravity := PersonalGravity.new()
	add_child(gravity)
	check(gravity.switch_to(FlatGravity.new(Vector3.UP)), "first switch")
	check(not gravity.switch_to(FlatGravity.new(Vector3.LEFT)), "too soon")
	await physics(20)
	check(gravity.switch_to(FlatGravity.new(Vector3.LEFT)), "after a moment")


func test_way_leads_around_a_cylinder() -> void:
	var field := CylinderGravity.new(Vector3.ZERO, Vector3.UP)
	var way := field.way(Vector3(2, 0, 0), Vector3(-2, 3, -0.01))
	near(way.y, 3.0, "along the axis")
	near(Vector2(way.x, way.z).length(), PI * 2.0, "half way around", 0.02)
	check(way.z < 0.0, "the shorter way around")
	near(FlatGravity.new(Vector3.DOWN).way(Vector3.ZERO, Vector3(1, 5, 2)), Vector3(1, 0, 2), "on a flat floor")
