class_name RifleView
extends Node3D
## The rifle and the hands that hold it, as the player sees them.

const HEAT_MATERIAL := "heat"
const VIEW := 68.0 ## Degrees from top to bottom.
const NEARNESS := 0.25 ## How close it is drawn, compared to where it is. This keeps it out of walls.
const HELD: Dictionary[Shader, Shader] = { ## From the shaders for models to those for things in the player's hands.
	preload("res://src/station/shaders/lit_surface.gdshader"): preload("res://src/station/shaders/held_surface.gdshader"),
	preload("res://src/station/shaders/lit_sticker.gdshader"): preload("res://src/station/shaders/held_sticker.gdshader"),
}

@export var rifle: Rifle
@export var heat: HeatGauge
@export var player: Player

var _heat_light: StandardMaterial3D
var _home: Vector3
var _sway := Vector2.ZERO
var _last_way := Basis.IDENTITY
var _stride := 0.0
var _dip := Spring.new(11.0)

@onready var _moves: AnimationPlayer = find_child("AnimationPlayer", true, false)
@onready var _muzzle: Node3D = $Muzzle
@onready var _flash: Effect = $Muzzle/Flash


func _ready() -> void:
	_home = position
	_prepare_materials()
	rifle.fired.connect(_on_fired)
	heat.overheated.connect(func() -> void: _play("vent"))
	heat.changed.connect(_on_heat)
	player.gravity_switched.connect(func(_target: GravityTarget) -> void: _play("switch"))
	player.landed.connect(func(speed: float) -> void: _dip.push(-clampf(speed * 0.05, 0.1, 1.0)))
	_moves.animation_finished.connect(func(_which: StringName) -> void: _moves.play("idle", 0.2))
	raise()


func raise() -> void:
	_moves.stop()
	_moves.play("raise")


## Where the muzzle appears to be in the world, which is drawn with a wider view than the rifle.
func muzzle() -> Vector3:
	var camera := get_viewport().get_camera_3d()
	var place := camera.to_local(_muzzle.global_position)
	var wider := tan(deg_to_rad(camera.fov * 0.5)) / tan(deg_to_rad(VIEW * 0.5))
	return camera.to_global(Vector3(place.x * wider, place.y * wider, place.z))


func _process(delta: float) -> void:
	var calm := 0.35 if Settings.value(&"calm_camera") else 1.0
	# The hands lag behind the view.
	var turn := (_last_way.inverse() * global_basis.orthonormalized()).get_euler()
	_last_way = global_basis.orthonormalized()
	_sway = (_sway + Vector2(turn.y, turn.x) * 0.5).limit_length(0.09) * exp(-9.0 * delta)
	# They bob with each stride and dip on landing.
	var pace := player.velocity.slide(player.up_direction).length() if player.is_on_floor() else 0.0
	_stride += pace * delta * 1.35
	var bob := Vector3(cos(_stride) * 0.006, -absf(sin(_stride)) * 0.008, 0) * minf(1.0, pace / 6.0)
	var dip := _dip.step(delta)
	position = _home + (bob + Vector3(_sway.x * 0.25, dip * 0.25 - _sway.y * 0.25, 0)) * calm
	rotation = Vector3(-_sway.y + dip * 0.5, -_sway.x, _sway.x * 0.8) * calm


func _play(move: String) -> void:
	if _moves.current_animation == "vent" and move != "raise":
		return
	_moves.stop()
	_moves.play(move)


func _on_fired(_end: Vector3, _normal: Vector3, _struck: Hurtbox) -> void:
	if not heat.is_locked():
		_play("fire")
	_flash.play()


func _on_heat(now: float) -> void:
	_heat_light.emission_energy_multiplier = now * now * 5.0


## Draws the rifle with a narrower view than the world, and in front of walls.
func _prepare_materials() -> void:
	for node in find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		# Nobody is holding it as far as lamps can see, and a rifle alone casts an odd shadow.
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in mesh.mesh.get_surface_count():
			mesh.set_surface_override_material(i, _held(mesh.get_active_material(i)))


func _held(source: Material) -> Material:
	var material: Material = source.duplicate()
	var surface := material as ShaderMaterial
	if surface:
		surface.shader = HELD[surface.shader]
		surface.set_shader_parameter("view", VIEW)
		surface.set_shader_parameter("nearness", NEARNESS)
		return surface
	var light := material as StandardMaterial3D
	light.use_z_clip_scale = true
	light.z_clip_scale = NEARNESS
	light.use_fov_override = true
	light.fov_override = VIEW
	if light.resource_name == HEAT_MATERIAL:
		light.emission_enabled = true
		_heat_light = light
	return light
