extends TestCase
## The bot walks around the station in the real game, without anyone to fight.

const PATIENCE := 60 * 120 ## Ticks.


func _main() -> Node:
	var main: Node = load("res://src/main.tscn").instantiate()
	add_child(main)
	await physics(5)
	return main


func test_one_can_walk_around_the_whole_station() -> void:
	var main: Node = await _main()
	var flow: GameFlow = main.get_node("Flow")
	var station := flow.stage.station
	flow.explore()
	flow.devices.enabled = false # The bot takes the place of the devices.
	var bot := Bot.new()
	bot.player = flow.player
	bot.run = flow.run
	bot.station = station
	bot.robots = flow.stage.robots
	flow.stage.add_child(bot)
	var entered: Array[int] = []
	flow.tour.room_entered.connect(func(index: int) -> void:
		entered.append(index)
		flow.run.index = station.next(index) # Where the bot goes.
		flow.run.heading_to.emit(flow.run.index, flow.run.plans[flow.run.index]))
	var most_robots := 0
	for i in PATIENCE:
		await physics(1)
		most_robots = maxi(most_robots, flow.stage.robots.get_child_count())
		if entered.size() > station.rooms.size():
			break
	check(entered == [0, 1, 2, 3, 4, 0], "rooms entered: %s, the player is at %s" % [entered, flow.player.global_position])
	check(most_robots == 0, "no robots come, saw %d" % most_robots)
	check(flow.state == GameFlow.State.PLAYING, "nothing ends it")


func test_a_run_is_as_before_after_a_tour() -> void:
	var main: Node = await _main()
	var flow: GameFlow = main.get_node("Flow")
	var vitals: Control = main.get_node("Interface/Hud/Edges/Vitals")
	flow.explore()
	check(flow.stage.station.doors.all(func(door: Door) -> bool: return not door.locked), "all doors are open")
	check(not vitals.visible, "nothing of a fight is shown")
	flow.pause()
	flow._on_chosen(&"Leave")
	check(flow.state == GameFlow.State.TITLE, "back at the title")
	flow.play()
	check(vitals.visible, "health is shown again")
	await physics(30)
	check(flow.stage.station.doors.all(func(door: Door) -> bool: return door.locked), "the doors are locked")
	await physics(240)
	check(flow.stage.robots.get_child_count() > 0, "robots come")
	flow.show_title()
