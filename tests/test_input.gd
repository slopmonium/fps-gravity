extends TestCase
## Gravity is aimed while the button is held, and switches when it is let go.


func test_key_aims_while_held_and_switches_when_let_go() -> void:
	var intent := PlayerIntent.new()
	var keys := DesktopInput.new()
	keys.intent = intent
	add_child(keys)
	keys._unhandled_input(_key(true))
	check(intent.aiming_gravity and not intent.take_switch(), "only aims while held")
	keys._unhandled_input(_key(false))
	check(not intent.aiming_gravity and intent.take_switch(), "switches when let go")


func test_nothing_switches_after_a_pause() -> void:
	var intent := PlayerIntent.new()
	var keys := DesktopInput.new()
	keys.intent = intent
	add_child(keys)
	keys._unhandled_input(_key(true))
	intent.clear()
	keys._unhandled_input(_key(false))
	check(not intent.aiming_gravity and not intent.take_switch(), "the pause called it off")


func test_finger_aims_while_held_and_switches_when_let_go() -> void:
	var main: Node = load("res://src/main.tscn").instantiate()
	add_child(main)
	await physics(3)
	var touch: TouchControls = main.get_node("Interface/Touch")
	var intent := PlayerIntent.new()
	touch.intent = intent
	touch.active = true
	var button := touch._gravity.middle(touch.size)
	touch._input(_finger(button, true))
	check(intent.aiming_gravity and not intent.take_switch(), "only aims while held")
	var drag := InputEventScreenDrag.new()
	drag.index = 1
	drag.relative = Vector2(-20, 0)
	touch._input(drag)
	check(intent.take_look().x < 0.0, "the same finger looks around")
	touch._input(_finger(button, false))
	check(not intent.aiming_gravity and intent.take_switch(), "switches when let go")


func test_marker_shows_only_while_aiming() -> void:
	box_room()
	var player: Player = load("res://src/player/player.tscn").instantiate()
	add_child(player)
	player.place(Transform3D(Basis.IDENTITY, Vector3(0, 0.95, 0)))
	var marker: GravityMarker = player.get_node("Marker")
	player.intent.look(Vector2(0, 0.3))
	await physics(5)
	check(not marker.visible, "hidden at first")
	player.intent.aim_gravity()
	await physics(5)
	check(marker.visible, "shown while aiming")
	player.intent.switch_gravity()
	await physics(5)
	check(not marker.visible, "hidden after the switch")


func _key(pressed: bool) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = &"switch_gravity"
	event.pressed = pressed
	return event


func _finger(place: Vector2, pressed: bool) -> InputEventScreenTouch:
	var event := InputEventScreenTouch.new()
	event.index = 1
	event.position = place
	event.pressed = pressed
	return event
