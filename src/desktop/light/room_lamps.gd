class_name RoomLamps
extends Node3D
## The lamps of one room, as they are in its .blend. art/tools/lamps.py wrote them down.

const FAINTEST := 0.03 ## A lamp reaches as far as it makes something white this bright.

var _lamps: Array[AreaLight3D] = [] ## The strongest first.


func _init(lamps: Array) -> void:
	for lamp: Dictionary in lamps:
		_lamps.append(_make(lamp))
	_lamps.sort_custom(func(a: Light3D, b: Light3D) -> bool: return a.light_energy > b.light_energy)
	for lamp in _lamps:
		add_child(lamp)


func count() -> int:
	return _lamps.size()


## Only the strongest lamps cast shadows, as each one costs time.
func cast_shadows(how_many: int) -> void:
	for i in _lamps.size():
		_lamps[i].shadow_enabled = i < how_many


## Turns a sun to where it shines in the .blend, just as bright.
static func aim_sun(sun: DirectionalLight3D, described: Dictionary) -> void:
	sun.basis = Basis(turn_of(described))
	sun.light_color = colour_of(described)
	sun.light_energy = described.energy


static func colour_of(lamp: Dictionary) -> Color:
	return Color(lamp.colour[0], lamp.colour[1], lamp.colour[2]).linear_to_srgb()


static func turn_of(lamp: Dictionary) -> Quaternion:
	return Quaternion(lamp.turn[0], lamp.turn[1], lamp.turn[2], lamp.turn[3]).normalized()


func _make(lamp: Dictionary) -> AreaLight3D:
	var made := AreaLight3D.new()
	made.transform = Transform3D(Basis(turn_of(lamp)), Vector3(lamp.at[0], lamp.at[1], lamp.at[2]))
	made.area_size = Vector2(lamp.size[0], lamp.size[1])
	made.area_normalize_energy = true
	made.area_attenuation = 2.0
	made.area_range = sqrt(lamp.energy / FAINTEST)
	made.light_color = colour_of(lamp)
	made.light_energy = lamp.energy
	made.light_bake_mode = Light3D.BAKE_DYNAMIC
	made.layers |= Mirror.SHOWN_LAYER
	return made
