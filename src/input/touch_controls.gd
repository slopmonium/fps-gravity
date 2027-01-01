class_name TouchControls
extends Control
## Controls for thumbs: a stick wherever the left one lands, the right one looks, and buttons.
## The fire and gravity buttons look too while they are held.

signal pause_pressed

const TURN := 0.0048 ## Radians for each unit that a finger moves.
const STICK := 85.0
const COLOUR := Color(0.75, 0.93, 1.0)

@export var aim_assist: AimAssist
@export var eye: Node3D

var intent: PlayerIntent
var active := false:
	set(value):
		active = value
		_let_go()
		visible = value

var _stick_finger := -1
var _stick_from := Vector2.ZERO
var _stick_to := Vector2.ZERO
var _look_finger := -1
var _places: Dictionary[int, Vector2] = {} ## Where each finger was last.

var _fire := TouchButton.new(Vector2(165, 235), 74.0, TouchIcons.fire)
var _jump := TouchButton.new(Vector2(95, 88), 54.0, TouchIcons.jump)
var _gravity := TouchButton.new(Vector2(318, 118), 64.0, TouchIcons.gravity)
var _pause := TouchButton.new(Vector2(56, 0), 32.0, TouchIcons.pause)


func _ready() -> void:
	resized.connect(_place_pause)
	visibility_changed.connect(_let_go)
	_place_pause()


func _input(event: InputEvent) -> void:
	if not active or not is_visible_in_tree():
		return
	event = make_input_local(event)
	if event is InputEventScreenTouch:
		if event.pressed:
			_press(event.index, event.position)
		else:
			_lift(event.index)
		queue_redraw()
	elif event is InputEventScreenDrag:
		_drag(event.index, event.position)


func _press(finger: int, place: Vector2) -> void:
	_places[finger] = place
	if _pause.has_place(place, size):
		pause_pressed.emit()
	elif _fire.has_place(place, size):
		_fire.finger = finger
		intent.firing = true
	elif _jump.has_place(place, size):
		_jump.finger = finger
		intent.jump()
	elif _gravity.has_place(place, size):
		_gravity.finger = finger
		intent.aim_gravity()
	elif place.x < size.x * 0.45:
		_stick_finger = finger
		_stick_from = place
		_stick_to = place
	else:
		_look_finger = finger


func _lift(finger: int) -> void:
	_places.erase(finger)
	if finger == _fire.finger:
		intent.firing = false
	if finger == _gravity.finger:
		intent.switch_gravity()
	if finger == _stick_finger:
		_stick_finger = -1
		intent.move = Vector2.ZERO
	if finger == _look_finger:
		_look_finger = -1
	for button: TouchButton in [_fire, _jump, _gravity]:
		if button.finger == finger:
			button.finger = -1


func _drag(finger: int, place: Vector2) -> void:
	if not _places.has(finger):
		return
	# Not `event.relative`: on the web, Godot mixes up the fingers in it when there are several.
	var by := place - _places[finger]
	_places[finger] = place
	if finger == _stick_finger:
		_stick_to = place
		var lean := (place - _stick_from) / STICK
		if lean.length() > 1.0: # The stick comes along with a finger that goes too far.
			_stick_from = place - lean.normalized() * STICK
			lean = lean.normalized()
		intent.move = Vector2(lean.x, -lean.y) if lean.length() > 0.12 else Vector2.ZERO
		queue_redraw()
	elif finger == _look_finger or finger == _fire.finger or finger == _gravity.finger:
		var turn: Vector2 = by * TURN * Settings.value(&"touch_speed")
		turn *= aim_assist.ease_look(eye.global_position, -eye.global_basis.z)
		intent.look(Vector2(turn.x, turn.y if Settings.value(&"invert_y") else -turn.y))


func _draw() -> void:
	for button: TouchButton in [_fire, _jump, _gravity, _pause]:
		button.draw(self, size, COLOUR)
	if _stick_finger >= 0:
		draw_arc(_stick_from, STICK, 0.0, TAU, 48, Color(COLOUR, 0.45), 2.5, true)
		draw_circle(_stick_to, 34.0, Color(COLOUR, 0.35))
	else:
		draw_arc(Vector2(170, size.y - 170), STICK, 0.0, TAU, 48, Color(COLOUR, 0.16), 2.5, true)


func _place_pause() -> void:
	_pause.from_corner.y = size.y - 52.0
	queue_redraw()


func _let_go() -> void:
	_places.clear()
	_stick_finger = -1
	_look_finger = -1
	for button: TouchButton in [_fire, _jump, _gravity]:
		button.finger = -1
	if intent:
		intent.clear()
	queue_redraw()
