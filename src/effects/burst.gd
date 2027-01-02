class_name Burst
extends Effect
## Sparks, a flash that grows and fades, and a lamp for big ones.

@export var flash: MeshInstance3D
@export var lamp: OmniLight3D
@export var growth := Vector2(0.3, 1.0) ## Size of the flash at the start and at the end.
@export var brightness := 3.0

var _fade: Fade


func _ready() -> void:
	super()
	if flash:
		_fade = Fade.new(flash)


func _show_at(moment: float) -> void:
	var gone := 1.0 - moment
	if flash:
		flash.scale = Vector3.ONE * lerpf(growth.x, growth.y, 1.0 - gone * gone * gone)
		_fade.leave(gone)
	if lamp:
		lamp.light_energy = brightness * gone * gone
