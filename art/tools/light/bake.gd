extends SceneTree
## Bakes the light of rooms with Godot's lightmapper, in the editor, as only that can bake:
##
##     godot --editor --path . --script res://art/tools/light/bake.gd -- dock atrium
##
## Without names, it bakes all rooms. `--rays=32` is much quicker and shows if a new lamp does what it should.

const BakeButton := preload("res://art/tools/light/bake_button.gd")
const Files := preload("res://art/tools/light/light_files.gd")
const LitRoom := preload("res://art/tools/light/lit_room.gd")

const ROOMS := "res://assets/rooms"
const LIGHTMAPPING := "rendering/lightmapping/"
const RAYS := "--rays="
const RAY_COUNT := "bake_quality/high_quality_ray_count"
const FEWEST_RAYS := 32 ## With less than it does at once without a graphics card, the lightmapper gives broken light.


func _initialize() -> void:
	_bake_all()


func _bake_all() -> void:
	while not EditorInterface.get_resource_filesystem() or EditorInterface.get_resource_filesystem().is_scanning():
		await process_frame
	var wanted: Array[String] = []
	var rays: int = ProjectSettings.get_setting(LIGHTMAPPING + RAY_COUNT)
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with(RAYS):
			rays = argument.trim_prefix(RAYS).to_int()
		else:
			wanted.append(argument)
	if wanted.is_empty():
		wanted = _all_rooms()
	if RenderingServer.get_video_adapter_type() == RenderingDevice.DEVICE_TYPE_CPU:
		# Without a graphics card there is none that would hang, so that it can do more at once.
		_lightmapping("bake_performance/max_rays_per_pass", FEWEST_RAYS)
		_lightmapping("bake_performance/region_size", 1024)
	var button := BakeButton.new(self)
	for title: String in wanted:
		for what: LitRoom.Light in [LitRoom.Light.ALL, LitRoom.Light.BOUNCED]:
			var start := Time.get_ticks_msec()
			# A texel of bounced light is the average of several, so that each needs less.
			_lightmapping(RAY_COUNT, maxi(rays if what == LitRoom.Light.ALL else rays / 2, FEWEST_RAYS))
			var room := LitRoom.new(ROOMS.path_join(title), what)
			root.add_child(room)
			var files := Files.new(ROOMS.path_join(title), room, what)
			files.prepare()
			await room.settle()
			await button.press(room, room.gi)
			files.keep()
			room.free()
			print("Baked %s in %d s: %s" % [title, (Time.get_ticks_msec() - start) / 1000, LitRoom.Light.find_key(what)])
	quit()


func _all_rooms() -> Array[String]:
	var found: Array[String] = []
	for file in DirAccess.get_files_at(ROOMS):
		if file.ends_with(".glb"):
			found.append(file.get_basename())
	return found


## Only for this run, as nothing saves it.
func _lightmapping(setting: String, value: int) -> void:
	ProjectSettings.set_setting(LIGHTMAPPING + setting, value)
