extends TestCase


func test_spring_returns_to_rest_however_slow_the_game_runs() -> void:
	for delta: float in [1.0 / 240.0, 1.0 / 60.0, 0.15, 1.0]:
		var spring := Spring.new(11.0)
		spring.push(-1.0)
		var farthest := 0.0
		for i in ceili(3.0 / delta):
			farthest = maxf(farthest, absf(spring.step(delta)))
		near(spring.step(delta), 0.0, "at rest with steps of %.3f s" % delta)
		check(farthest < 0.1, "never goes far, went %f" % farthest)


func test_touch_look_is_eased_only_over_targets() -> void:
	var assist := AimAssist.new()
	add_child(assist)
	assist.enabled = true
	var target := Node3D.new()
	add_child(target)
	target.position = Vector3(0, 0, -10)
	target.add_to_group(AimAssist.TARGETS)
	await physics(2)
	near(assist.ease_look(Vector3.ZERO, Vector3.FORWARD), assist.slowest, "on the target")
	near(assist.ease_look(Vector3.ZERO, Vector3.RIGHT), 1.0, "away from it")
	near(assist.bend(Vector3.ZERO, Vector3(0.02, 0, -1).normalized()), Vector3.FORWARD, "a near miss is bent")
	assist.enabled = false
	near(assist.ease_look(Vector3.ZERO, Vector3.FORWARD), 1.0, "off")
