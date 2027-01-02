extends TestCase
## Files that are left out of a version must not be missed in it.

const PRESETS := "res://export_presets.cfg"


func test_web_version_has_all_it_uses() -> void:
	var left_out := _left_out_of("Web")
	check(not left_out.is_empty(), "the web version leaves something out")
	var seen := 0
	for path in _files_in("res://src"):
		if _matches(path, left_out):
			continue
		for dependency in ResourceLoader.get_dependencies(path):
			var used := dependency.get_slice("::", dependency.get_slice_count("::") - 1)
			seen += 1
			check(not _matches(used, left_out), "%s uses %s, which the web version is built without" % [path, used])
	check(seen > 100, "dependencies are found")


func _left_out_of(preset: String) -> PackedStringArray:
	var presets := ConfigFile.new()
	presets.load(PRESETS)
	for section in presets.get_sections():
		if presets.get_value(section, "name", "") == preset:
			return String(presets.get_value(section, "exclude_filter")).split(",", false)
	return []


func _matches(path: String, patterns: PackedStringArray) -> bool:
	for pattern in patterns:
		if path.trim_prefix("res://").matchn(pattern.strip_edges()):
			return true
	return false


func _files_in(folder: String) -> PackedStringArray:
	var files: PackedStringArray = []
	for file in DirAccess.get_files_at(folder):
		if file.get_extension() in ["tscn", "tres", "gd"]:
			files.append(folder.path_join(file))
	for inner in DirAccess.get_directories_at(folder):
		files.append_array(_files_in(folder.path_join(inner)))
	return files
