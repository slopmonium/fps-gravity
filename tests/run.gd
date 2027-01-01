extends SceneTree
## Runs the tests: godot --headless --fixed-fps 60 --script res://tests/run.gd [-- name ...]

func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var only := OS.get_cmdline_user_args()
	var failed := 0
	var passed := 0
	for file in DirAccess.get_files_at("res://tests"):
		if not file.begins_with("test_") or not file.ends_with(".gd") or file == "test_case.gd":
			continue
		if not only.is_empty() and not only.has(file.trim_prefix("test_").trim_suffix(".gd")):
			continue
		var script: GDScript = load("res://tests/" + file)
		if script == null or not script.can_instantiate():
			printerr("FAIL %s does not load" % file)
			failed += 1
			continue
		for method in script.get_script_method_list():
			if not method.name.begins_with("test_"):
				continue
			var case: TestCase = script.new()
			root.add_child(case)
			await case.call(method.name)
			if case.failures.is_empty():
				passed += 1
			else:
				failed += 1
				printerr("FAIL %s %s\n  %s" % [file, method.name, "\n  ".join(case.failures)])
			case.queue_free()
			await process_frame
	print("%d passed, %d failed" % [passed, failed])
	quit(1 if failed or passed == 0 else 0)
