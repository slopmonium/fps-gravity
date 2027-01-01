extends TestCase
## The bot plays the real game from the title to the end.

const PATIENCE := 60 * 75 ## Ticks without any progress, after which the bot must be stuck.


func test_bot_wins_the_campaign_and_goes_on() -> void:
	var main: Node = load("res://src/main.tscn").instantiate()
	add_child(main)
	await physics(5)
	var flow: GameFlow = main.get_node("Flow")
	flow.play()
	flow.devices.enabled = false # The bot takes the place of the devices.
	var bot := Bot.new()
	bot.player = flow.player
	bot.run = flow.run
	bot.station = flow.stage.station
	bot.robots = flow.stage.robots
	flow.stage.add_child(bot)

	var entered: Array[int] = []
	var lost := [0.0]
	var ticks := [0]
	var start := [0]
	flow.run.room_entered.connect(func(index: int, _plan: RoomPlan) -> void:
		entered.append(index)
		start[0] = ticks[0]
		lost[0] = 0.0)
	flow.run.room_cleared.connect(func(index: int) -> void:
		print("  room %d cleared in %d s, health lost %d, %d points" % [index, (ticks[0] - start[0]) / 60, lost[0], flow.score.points]))
	flow.player.health.hurt.connect(func(amount: float) -> void:
		lost[0] += amount
		flow.player.health.heal(1000.0))
	flow.player.health.most = 100000.0
	flow.player.health.refill()

	var moved_on := [0]
	flow.score.scored.connect(func(_points: int, _in_air: bool) -> void: moved_on[0] = ticks[0])
	flow.stage.rifle.fired.connect(func(_end: Vector3, _normal: Vector3, struck: Hurtbox) -> void:
		if struck:
			moved_on[0] = ticks[0])
	while flow.state == GameFlow.State.PLAYING and ticks[0] - moved_on[0] < PATIENCE:
		ticks[0] += 1
		await physics(1)
	if flow.state == GameFlow.State.PLAYING:
		for robot: Robot in flow.stage.robots.get_children():
			print("  left: %s at %s, seen %s, %d hp" % [robot.name, robot.global_position, robot.sees_target(), robot.health.current])
	check(entered == [0, 1, 2, 3, 4], "rooms entered: %s, now heading to %d with the player at %s" % [entered, flow.run.index, flow.player.global_position])
	check(flow.state == GameFlow.State.OVER, "the campaign is won")
	check(flow.score.points > 5000, "points: %d" % flow.score.points)
	if flow.state != GameFlow.State.OVER:
		return

	flow._on_chosen(&"KeepGoing")
	flow.devices.enabled = false
	check(flow.score.points == 0 and flow.run.is_endless, "endless starts with no points")
	moved_on[0] = ticks[0]
	while flow.run.rooms_cleared < 2 and ticks[0] - moved_on[0] < PATIENCE:
		ticks[0] += 1
		await physics(1)
	check(flow.run.rooms_cleared >= 2, "two endless rooms cleared")
