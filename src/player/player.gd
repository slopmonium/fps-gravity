class_name Player
extends CharacterBody3D
## The player's body: moves as `intent` asks, under a gravity of its own.

signal gravity_switched(target: GravityTarget)
signal gravity_refused ## Nothing there to fall towards.
signal jumped
signal landed(speed: float)

const COYOTE_TIME := 0.1
const JUMP_MEMORY := 0.12
const ALIGNED := deg_to_rad(20.0)

@export var locomotion: Locomotion

var intent := PlayerIntent.new()

var _righting := Upright.new()
var _since_ground := 0.0
var _jump_asked := 0.0
var _was_grounded := true

@onready var gravity: PersonalGravity = $Gravity
@onready var view: ViewRig = $View
@onready var health: Health = $Health
@onready var shield: Shield = $Shield
@onready var armour: Armour = $Armour
@onready var _shape: BodyShape = $Shape


func _process(_delta: float) -> void:
	view.look(intent.take_look())


func _physics_process(delta: float) -> void:
	if intent.take_switch():
		_switch_gravity()
	var down := gravity.down_at(global_position)
	_stand_up(down, delta)
	_remember_jump(delta)

	up_direction = -down
	var grounded := is_on_floor()
	velocity = locomotion.step(velocity, view.along_floor(intent.move), down, grounded, delta)
	if _may_jump():
		velocity = locomotion.jump(velocity, down)
		_jump_asked = 0.0
		_since_ground = COYOTE_TIME
		jumped.emit()
	var fall_speed := velocity.dot(down)
	move_and_slide()
	_notice_ground(fall_speed, delta)


## Puts the player somewhere at once, standing as `where` does.
func place(where: Transform3D) -> void:
	var stance := where.orthonormalized()
	global_transform = stance
	velocity = Vector3.ZERO
	gravity.reset(FlatGravity.new(-stance.basis.y))
	view.face(stance.basis)
	intent.clear()
	_was_grounded = true
	reset_physics_interpolation()


## Starts over somewhere, in good health.
func revive(where: Transform3D) -> void:
	place(where)
	health.refill()
	shield.refill()


func is_airborne() -> bool:
	return _since_ground > COYOTE_TIME


func aimed_gravity() -> GravityTarget:
	return GravityAim.look(get_world_3d().direct_space_state, view.global_position, -view.global_basis.z)


func _switch_gravity() -> void:
	var target := aimed_gravity()
	if target == null:
		gravity_refused.emit()
	elif gravity.switch_to(target.field()):
		view.level()
		_since_ground = COYOTE_TIME
		gravity_switched.emit(target)


func _stand_up(down: Vector3, delta: float) -> void:
	global_basis = _righting.step(global_basis, -down, view.heading(), delta)
	var sank := _shape.fit(global_basis.y.angle_to(-down) < ALIGNED, delta)
	if sank > 0.0 and is_on_floor():
		global_position -= down * sank # Stand up from the floor, not through it.


func _remember_jump(delta: float) -> void:
	_jump_asked = JUMP_MEMORY if intent.take_jump() else maxf(0.0, _jump_asked - delta)


func _may_jump() -> bool:
	return _jump_asked > 0.0 and _since_ground < COYOTE_TIME


func _notice_ground(fall_speed: float, delta: float) -> void:
	var grounded := is_on_floor()
	_since_ground = 0.0 if grounded else _since_ground + delta
	if grounded and not _was_grounded:
		landed.emit(fall_speed)
	_was_grounded = grounded
