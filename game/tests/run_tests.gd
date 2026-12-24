extends SceneTree
## Headless test runner: godot --headless --path game --script res://tests/run_tests.gd [-- filter]
## Runs every res://tests/**/test_*.gd (TestCase subclasses). Exit code 0 only when all pass.

const ROOT := "res://tests"


## Runs on the first frame instead of _initialize: only then scenes added to the root get their _ready.
func _process(_delta: float) -> bool:
	var filter := ""
	var args := OS.get_cmdline_user_args()
	if not args.is_empty():
		filter = args[0]
	var files := PackedStringArray()
	_collect(ROOT, files)
	files.sort()
	var passed := 0
	var failed := _compile_all("res://")
	for path: String in files:
		var script: GDScript = load(path)
		if script == null or not script.can_instantiate():
			continue  # Already reported by _compile_all.
		for method: Dictionary in script.get_script_method_list():
			var name: String = method["name"]
			if not name.begins_with("test_") or (not filter.is_empty() and not (path + name).contains(filter)):
				continue
			var test: TestCase = script.new()
			test.call(name)
			if test.failures.is_empty():
				passed += 1
			else:
				failed += 1
				for failure: String in test.failures:
					printerr("FAIL %s::%s: %s" % [path.get_file(), name, failure])
	print("TESTS passed=%d failed=%d" % [passed, failed])
	quit(1 if failed > 0 or passed == 0 else 0)
	return false


func _collect(dir_path: String, out: PackedStringArray) -> void:
	for sub: String in DirAccess.get_directories_at(dir_path):
		_collect(dir_path.path_join(sub), out)
	for file: String in DirAccess.get_files_at(dir_path):
		if file.begins_with("test_") and file.ends_with(".gd") and file != "test_case.gd":
			out.append(dir_path.path_join(file))


## Compiles every project script so parse errors and typed-GDScript warnings-as-errors fail the run.
func _compile_all(dir_path: String) -> int:
	var broken := 0
	for sub: String in DirAccess.get_directories_at(dir_path):
		if not sub.begins_with("."):
			broken += _compile_all(dir_path.path_join(sub))
	for file: String in DirAccess.get_files_at(dir_path):
		if file.ends_with(".gd"):
			var script: GDScript = load(dir_path.path_join(file))
			if script == null or not script.can_instantiate():
				broken += 1
				printerr("FAIL compile %s" % dir_path.path_join(file))
	return broken
