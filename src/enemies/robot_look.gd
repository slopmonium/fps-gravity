class_name RobotLook
extends Node3D
## How a robot looks while it appears, is hit, warns and moves. Holds its model.

const FLASH := preload("res://src/enemies/flash.tres")
const APPEAR_TIME := 0.9

@export var robot: Robot
@export var spinning: Array[Node3D] = [] ## Parts that turn around their forward axis.
@export var crawler: CrawlerMind

var _meshes: Array[MeshInstance3D] = []
var _flash := 0.0
var _moves: AnimationPlayer


func _ready() -> void:
	for node in find_children("*", "MeshInstance3D", true, false):
		_meshes.append(node)
	_moves = find_child("AnimationPlayer", true, false) as AnimationPlayer
	robot.get_node("Armour").struck.connect(func(_hit: Hit) -> void: flash(0.07))
	if crawler:
		crawler.leaping.connect(flash)
	_appear()


func flash(time: float) -> void:
	_flash = maxf(_flash, time)
	for mesh in _meshes:
		mesh.material_overlay = FLASH


func _process(delta: float) -> void:
	if _flash > 0.0:
		_flash -= delta
		if _flash <= 0.0:
			for mesh in _meshes:
				mesh.material_overlay = null
	for part in spinning:
		part.rotate_object_local(Vector3.FORWARD, delta * 3.0)
	if crawler:
		_play("leap" if crawler.is_leaping() else "walk" if crawler.is_walking() else "idle")


func _play(move: String) -> void:
	if _moves.current_animation != move:
		_moves.play(move, 0.15)


func _appear() -> void:
	var full := scale
	scale = full * 0.05
	flash(APPEAR_TIME)
	var tween := create_tween()
	tween.tween_property(self, "scale", full, APPEAR_TIME).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func() -> void: robot.awake = not robot.health.is_dead())
