extends Node3D
## A room with its lamps, ready to have its light baked.

enum Light {
	ALL, ## For surfaces and things without real lamps.
	BOUNCED, ## Only what comes off walls, for computers, where the lamps are real.
}

const LIT: Dictionary[Shader, Shader] = { ## Baking needs the paint alone, without the light that was baked before.
	preload("res://src/station/shaders/surface.gdshader"): preload("res://src/station/shaders/lit_surface.gdshader"),
	preload("res://src/station/shaders/sticker.gdshader"): preload("res://src/station/shaders/lit_sticker.gdshader"),
}
const LAMP_SHARE := 0.5 ## Godot 4.8 bakes area lamps twice as bright as it draws them.
const PIECE := 6.0 ## Metres. Shadows fall away from the middle of a lamp, so long ones are baked in pieces.
const FAR := 200.0 ## Metres. In a bake, lamps may reach everywhere.
const BORDER := 10 ## Texels that the lightmapper needs around a map for its denoiser.
const BOUNCES := 5
const BOUNCED_TEXELS := 0.5 ## Bounced light is soft, so that half the texels are enough.
const LAMP := "lamp" ## The material of white lamps.

var gi: LightmapGI
var looks: MeshInstance3D
var stickers: MeshInstance3D ## Null if the room has none.
var space: AABB ## The inside of the room.

var _what: Light
var _room: Room
var _light: Dictionary ## What the room's .blend says about lamps and more.


## `path` is that of the room's files, without what comes after the name.
func _init(path: String, what: Light) -> void:
	_what = what
	name = "Bake"
	_light = (load(path + "_lamps.json") as JSON).data
	_room = (load(path + ".glb") as PackedScene).instantiate()
	add_child(_room)
	space = AABB(_room.low, _room.high - _room.low)
	_add_lamps()
	_set_up_gi()


func _ready() -> void:
	_dress() # By now, the room has laid pictures on its materials.
	# The lightmapper skips nodes without an owner.
	for node: Node in find_children("*", "", true, false):
		if node.owner == null:
			node.owner = self


## The renderer gives pictures without anything in them until it knows the materials.
func settle() -> void:
	var materials: Array[RID] = []
	for i in looks.mesh.get_surface_count():
		materials.append(looks.get_surface_override_material(i).get_rid())
	var paint: Image = null
	while paint == null or paint.get_used_rect().size == Vector2i.ZERO:
		await get_tree().process_frame
		paint = RenderingServer.bake_render_uv2(looks.mesh.get_rid(), materials, Vector2i(64, 64))[RenderingServer.BAKE_CHANNEL_ALBEDO_ALPHA]


func _add_lamps() -> void:
	var pieces: Array = []
	for lamp: Dictionary in _light.areas:
		pieces.append_array(_cut(lamp))
	var lamps := RoomLamps.new(pieces)
	_room.add_child(lamps)
	for lamp: AreaLight3D in lamps.get_children():
		lamp.light_energy *= LAMP_SHARE
		lamp.area_range = FAR
		lamp.light_size = sqrt(lamp.area_size.x * lamp.area_size.y / PI)
		lamp.light_bake_mode = _mode()
	if _light.sun:
		var sun := DirectionalLight3D.new()
		RoomLamps.aim_sun(sun, _light.sun)
		sun.light_bake_mode = _mode()
		_room.add_child(sun)


func _mode() -> Light3D.BakeMode:
	return Light3D.BAKE_STATIC if _what == Light.ALL else Light3D.BAKE_DYNAMIC


func _cut(lamp: Dictionary) -> Array[Dictionary]:
	var pieces: Array[Dictionary] = []
	var count := Vector2i(ceili(lamp.size[0] / PIECE), ceili(lamp.size[1] / PIECE))
	var turn := Basis(RoomLamps.turn_of(lamp))
	for x in count.x:
		for y in count.y:
			var away: Vector3 = turn.x * ((x + 0.5) / count.x - 0.5) * lamp.size[0] \
					+ turn.y * ((y + 0.5) / count.y - 0.5) * lamp.size[1]
			var piece := lamp.duplicate()
			piece.at = [lamp.at[0] + away.x, lamp.at[1] + away.y, lamp.at[2] + away.z]
			piece.size = [lamp.size[0] / count.x, lamp.size[1] / count.y]
			piece.energy = lamp.energy / (count.x * count.y)
			pieces.append(piece)
	return pieces


func _dress() -> void:
	for mesh: MeshInstance3D in _room.find_children("*", "MeshInstance3D", false, false):
		mesh.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	looks = _room.get_node("Looks")
	looks.gi_mode = GeometryInstance3D.GI_MODE_STATIC
	stickers = _room.get_node_or_null("Stickers")
	var texels: int = _light.texels if _what == Light.ALL else int(_light.texels * BOUNCED_TEXELS)
	(looks.mesh as ArrayMesh).lightmap_size_hint = Vector2i.ONE * (texels - BORDER)
	for i in looks.mesh.get_surface_count():
		# A copy, as the room is baked more than once.
		var material: ShaderMaterial = looks.mesh.surface_get_material(i).duplicate()
		material.shader = LIT.get(material.shader, material.shader)
		var shine: Variant = material.get_shader_parameter("glow_strength")
		if shine:
			material.set_shader_parameter("glow_strength", shine * _share_of_glow(looks.mesh.surface_get_name(i)))
		looks.set_surface_override_material(i, material)


## How much of its shine a material gives to the room.
func _share_of_glow(material: String) -> float:
	return _light.glow if _what == Light.ALL or material == LAMP else _light.coloured_glow


## The lightmapper takes what is next to this node, which is the one that the game has too.
func _set_up_gi() -> void:
	gi = _room.get_node("Light")
	gi.quality = LightmapGI.BAKE_QUALITY_HIGH
	gi.interior = true
	gi.bounces = BOUNCES
	# Next to thin strips of light, a texel is either too bright or too dark without this.
	gi.supersampling = _what == Light.BOUNCED
	gi.generate_probes_subdiv = LightmapGI.GENERATE_PROBES_SUBDIV_16
	gi.environment_mode = LightmapGI.ENVIRONMENT_MODE_CUSTOM_COLOR
	gi.environment_custom_color = Color(_light.sky[0], _light.sky[1], _light.sky[2])
