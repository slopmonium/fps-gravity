extends TestCase
## Gravity is aimed while the button is held, and switches when it is let go. Each finger is followed by itself.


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
	var touch := await _touch_controls()
	var intent := touch.intent
	var button := touch._gravity.middle(touch.size)
	touch._input(_finger(button, true))
	check(intent.aiming_gravity and not intent.take_switch(), "only aims while held")
	touch._input(_drag(button + Vector2(-20, 0)))
	check(intent.take_look().x < 0.0, "the same finger looks around")
	touch._input(_finger(button, false))
	check(not intent.aiming_gravity and intent.take_switch(), "switches when let go")


func test_two_fingers_do_not_disturb_each_other() -> void:
	var touch := await _touch_controls()
	var left := Vector2(200, touch.size.y - 200)
	var right := touch.size * Vector2(0.7, 0.3)
	touch._input(_finger(left, true, 7))
	touch._input(_finger(right, true, 8))
	touch.intent.take_look()
	# Godot for the web says how far a finger is from where another one was.
	var mixed_up := right - left
	touch._input(_drag(left + Vector2(0, -60), 7, mixed_up))
	check(touch.intent.take_look() == Vector2.ZERO, "the thumb on the stick does not turn the view")
	check(touch.intent.move.y > 0.5, "it walks")
	touch._input(_drag(right + Vector2(10, 0), 8, mixed_up))
	var turn: float = 10.0 * TouchControls.TURN * Settings.value(&"touch_speed")
	near(touch.intent.take_look().x, turn, "the other turns the view as far as it moved", 0.001)


func test_controls_keep_out_of_the_notch() -> void:
	var touch := await _touch_controls()
	var whole := touch.get_global_rect()
	ScreenEdges.margins = ScreenEdges.read("59px 0px 59px 21px 852 393", Vector2(852, 393) * 2.0)
	check(touch.get_global_rect() == whole.grow_individual(-118, 0, -118, -42), "the controls move in")
	touch._input(_finger(touch._gravity.middle(touch.size) + Vector2(118, 0), true))
	check(touch.intent.aiming_gravity, "fingers find the button where it is drawn")
	ScreenEdges.margins = Vector4.ZERO
	check(touch.get_global_rect() == whole, "and back out")
	check(ScreenEdges.read("", Vector2(1280, 720)) == Vector4.ZERO, "a page that says nothing has no notch")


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


func _touch_controls() -> TouchControls:
	var main: Node = load("res://src/main.tscn").instantiate()
	add_child(main)
	await physics(3)
	var touch: TouchControls = main.get_node("Interface/Safe/Touch")
	touch.intent = PlayerIntent.new()
	touch.active = true
	return touch


func _drag(place: Vector2, index := 1, relative := Vector2.ZERO) -> InputEventScreenDrag:
	var event := InputEventScreenDrag.new()
	event.index = index
	event.position = place
	event.relative = relative
	return event


func _finger(place: Vector2, pressed: bool, index := 1) -> InputEventScreenTouch:
	var event := InputEventScreenTouch.new()
	event.index = index
	event.position = place
	event.pressed = pressed
	return event
