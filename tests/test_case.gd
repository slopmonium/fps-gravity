class_name TestCase
extends Node
## Base of all tests. Every method whose name begins with `test_` is run on its own.

var failures: PackedStringArray


func check(ok: bool, what: String) -> void:
	if not ok:
		failures.append(what)


func near(a: Variant, b: Variant, what: String, margin := 0.01) -> void:
	var off: float = absf(a - b) if a is float or a is int else (a as Vector3).distance_to(b)
	check(off <= margin, "%s: %s is not %s" % [what, a, b])


func physics(frames: int) -> void:
	for i in frames:
		await get_tree().physics_frame


## A box that gravity can point at.
func wall(at: Vector3, size: Vector3, layer := Layers.STRUCTURE) -> StaticBody3D:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	body.collision_layer = layer
	add_child(body)
	body.global_position = at
	return body


func cylinder(at: Transform3D, radius: float, length: float) -> GravityCylinder:
	var body := GravityCylinder.new()
	body.radius = radius
	body.length = length
	var shape := CollisionShape3D.new()
	var form := CylinderShape3D.new()
	form.radius = radius
	form.height = length
	shape.shape = form
	body.add_child(shape)
	body.collision_layer = Layers.CYLINDERS
	add_child(body)
	body.global_transform = at
	return body


## A closed room, 20 m wide, with its floor at y = 0.
func box_room() -> void:
	wall(Vector3(0, -0.5, 0), Vector3(22, 1, 22))
	wall(Vector3(0, 20.5, 0), Vector3(22, 1, 22))
	wall(Vector3(-10.5, 10, 0), Vector3(1, 22, 22))
	wall(Vector3(10.5, 10, 0), Vector3(1, 22, 22))
	wall(Vector3(0, 10, -10.5), Vector3(22, 22, 1))
	wall(Vector3(0, 10, 10.5), Vector3(22, 22, 1))
