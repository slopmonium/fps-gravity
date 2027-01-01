class_name GravityCylinder
extends StaticBody3D
## A column or tube in a room that gravity can wrap around. Its axis is its own Y.

@export var radius := 1.0
@export var length := 1.0


func field() -> GravityField:
	return CylinderGravity.new(global_position, global_basis.y)
