extends TestCase
## How robots move, get damaged and break.

const PLAYER := preload("res://src/player/player.tscn")
const BOLTS := preload("res://src/combat/bolts.tscn")

var player: Player
var _bones: Dictionary[StringName, Transform3D] = {} ## Where they really are, after all modifiers.


func _robot(kind: String, where: Transform3D, player_at := Vector3(0, 0.95, 8)) -> Robot:
	player = PLAYER.instantiate()
	add_child(player)
	player.place(Transform3D(Basis.IDENTITY, player_at))
	player.health.most = INF
	player.health.refill()
	var bolts: Bolts = BOLTS.instantiate()
	add_child(bolts)
	var robot: Robot = load("res://src/enemies/%s.tscn" % kind).instantiate()
	robot.enlist(player, bolts)
	add_child(robot)
	robot.place(where)
	_watch(robot)
	return robot


func _watch(robot: Robot) -> void:
	var skeleton: Skeleton3D = robot.find_children("*", "Skeleton3D", true, false)[0]
	var last: SkeletonModifier3D = skeleton.find_children("*", "SkeletonModifier3D", false, false).back()
	last.modification_processed.connect(func() -> void:
		for bone in skeleton.get_bone_count():
			_bones[skeleton.get_bone_name(bone)] = skeleton.global_transform * skeleton.get_bone_global_pose(bone))


func _feet() -> Array[Vector3]:
	var feet: Array[Vector3] = []
	for bone: StringName in _bones:
		if bone.begins_with("foot"):
			feet.append(_bones[bone].origin)
	return feet


func _calm(robot: Robot) -> void:
	(robot.get_node("Mind") as CrawlerMind).leap_pause = INF
	(robot.get_node("Mind") as CrawlerMind).set("_leap_wait", INF)


func test_feet_stand_still_while_the_robot_walks() -> void:
	for kind: String in ["walker", "warden"]:
		box_room()
		var robot := _robot(kind, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 1.5, -8)))
		_calm(robot)
		await physics(80)
		var begun := robot.global_position
		var before := _feet()
		var still := 0
		var moved := 0
		var lowest := INF
		for frame in 60:
			await get_tree().process_frame
			var now := _feet()
			var resting := 0
			for i in now.size():
				lowest = minf(lowest, now[i].y)
				if now[i].distance_to(before[i]) < 0.005:
					resting += 1
			still += resting
			moved += now.size() - resting
			before = now
		check(robot.global_position.distance_to(begun) > 2.0, "%s walks" % kind)
		check(still > moved * 0.5, "%s: feet mostly stand still (%d of %d)" % [kind, still, still + moved])
		check(moved > 20, "%s: but they step" % kind)
		check(lowest > -0.03, "%s: no foot is in the floor, the lowest is at %.2f" % [kind, lowest])
		for child in get_children():
			child.free()
		_bones.clear()


func test_feet_find_a_ceiling_a_tube_and_a_crate() -> void:
	box_room()
	var robot := _robot("walker", Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, 19.5, -5)))
	_calm(robot)
	robot.target.gravity.reset(FlatGravity.new(Vector3.UP))
	await physics(100)
	for foot in _feet():
		check(foot.y > 19.6 and foot.y < 20.03, "on the ceiling: %s" % foot)
	robot.free()
	_bones.clear()

	var tube := cylinder(Transform3D(Basis.IDENTITY, Vector3(0, 10, 0)), 1.0, 20.0)
	robot = _robot("walker", Transform3D(Basis(Vector3.RIGHT, PI / 2), Vector3(0, 8, 1.6)))
	_calm(robot)
	robot.gravity.reset(CylinderGravity.new(tube.global_position, Vector3.UP))
	(robot.get_node("Mind") as CrawlerMind).close = 100.0 # It stays where it is.
	await physics(100)
	for foot in _feet():
		near(Vector2(foot.x, foot.z).length(), 1.0, "on the tube", 0.05)
	robot.free()
	_bones.clear()

	wall(Vector3(5.8, 0.1, 0), Vector3(1, 0.2, 4), Layers.PROPS)
	robot = _robot("walker", Transform3D(Basis.IDENTITY, Vector3(5, 0.5, 0)))
	_calm(robot)
	(robot.get_node("Mind") as CrawlerMind).close = 100.0
	await physics(100)
	var heights := _feet().map(func(foot: Vector3) -> float: return foot.y)
	near(heights.max() as float, 0.2, "a foot on the crate", 0.03)
	near(heights.min() as float, 0.0, "another on the floor", 0.03)


func test_guns_are_out_when_they_shoot() -> void:
	var guns := {"drone": ["gun"], "walker": ["gun_l", "gun_r"], "turret": ["barrel_l", "barrel_r"]}
	for kind: String in guns:
		box_room()
		var robot := _robot(kind, Transform3D(Basis(Vector3.UP, PI), Vector3(0, 0.0 if kind == "turret" else 1.0, 0)))
		var gunner: Gunner = robot.get_node("Gun")
		var skeleton: Skeleton3D = robot.find_children("*", "Skeleton3D", true, false)[0]
		var shots: Array[float] = []
		gunner.fired.connect(func(muzzle: Node3D) -> void:
			var nearest := INF
			for bone: String in guns[kind]:
				var box := PartBoxes.of(skeleton)[skeleton.find_bone(bone)].grow(0.12)
				var inside := _bones[StringName(bone)].affine_inverse() * muzzle.global_position
				nearest = minf(nearest, inside.distance_to(inside.clamp(box.position, box.end)))
			shots.append(nearest))
		for wait in 400:
			await physics(1)
			if shots.size() >= 2:
				break
		check(shots.size() >= 2, "%s shoots" % kind)
		for off in shots:
			near(off, 0.0, "%s: the shot comes out of the gun" % kind, 0.1)
		for child in get_children():
			child.free()
		_bones.clear()


func test_a_badly_damaged_robot_shows_it() -> void:
	box_room()
	var robot := _robot("walker", Transform3D(Basis.IDENTITY, Vector3(0, 0.5, -6)))
	_calm(robot)
	var smoke: CPUParticles3D = robot.get_node("Look/Wounds/Smoke")
	await physics(70)
	robot.health.lose(robot.health.most * 0.5)
	check(not smoke.emitting, "not yet")
	robot.health.lose(robot.health.most * 0.2)
	check(smoke.emitting, "smokes")
	var limps := [0]
	(robot.get_node("Look/Gait") as Gait).stepped.connect(func(_place: Vector3, limping: bool) -> void:
		limps[0] += int(limping))
	await physics(60)
	check(limps[0] > 0, "limps")


func test_wrecks_fall_to_the_robots_own_floor_and_go_away() -> void:
	for kind: String in ["drone", "walker", "turret", "warden"]:
		box_room()
		var wreckage := Wreckage.new()
		add_child(wreckage)
		# On the ceiling, so that down is up.
		var robot := _robot(kind, Transform3D(Basis(Vector3.RIGHT, PI), Vector3(0, 18, 0)), Vector3(0, 19.05, 8))
		player.gravity.reset(FlatGravity.new(Vector3.UP))
		await physics(70)
		robot.destroyed.connect(func(gone: Robot) -> void:
			wreckage.leave(gone)
			gone.queue_free())
		robot.health.lose(INF)
		await physics(150)
		check(not is_instance_valid(robot), "%s is gone" % kind)
		near(wreckage.get_child_count() as float, 1.0, "its wreck is there")
		var skeleton: Skeleton3D = wreckage.find_children("*", "Skeleton3D", true, false)[0]
		var boxes := PartBoxes.of(skeleton)
		for bone in skeleton.get_bone_count():
			if boxes[bone].has_volume():
				var middle := skeleton.global_transform * skeleton.get_bone_global_pose(bone) * boxes[bone].get_center()
				check(middle.y > 17.5 and middle.y < 20.05, "%s lies on the ceiling: %s" % [skeleton.get_bone_name(bone), middle])
		await physics(60 * 3)
		near(wreckage.get_child_count() as float, 0.0, "and is gone later")
		for child in get_children():
			child.free()
		_bones.clear()


func test_flashes_fade_in_every_renderer() -> void:
	var burst: Burst = load("res://src/effects/wall_hit.tscn").instantiate()
	add_child(burst)
	burst.play()
	var flash: Flash = burst.get_node("Flash")
	var begun := float((flash.light.material_override as ShaderMaterial).get_shader_parameter(&"strength"))
	await get_tree().create_timer(flash.lasts * 0.5).timeout
	var later := float((flash.light.material_override as ShaderMaterial).get_shader_parameter(&"strength"))
	check(later < begun * 0.8, "it fades: %.2f, %.2f" % [begun, later])
