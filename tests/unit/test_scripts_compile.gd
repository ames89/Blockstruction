extends GutTest
## The import step skips scripts that nothing uses yet. Loading all of them here
## makes typing errors show up.

const ROOTS: Array[String] = ["res://src", "res://levels", "res://tools"]


func test_every_script_compiles() -> void:
	var paths: Array[String] = []
	for root: String in ROOTS:
		_collect_scripts(root, paths)
	assert_gt(paths.size(), 0)
	for path: String in paths:
		var script: GDScript = load(path) as GDScript
		assert_true(script != null and script.can_instantiate(), path)


func _collect_scripts(dir: String, paths: Array[String]) -> void:
	for file: String in DirAccess.get_files_at(dir):
		if file.get_extension() == "gd":
			paths.append(dir.path_join(file))
	for child: String in DirAccess.get_directories_at(dir):
		_collect_scripts(dir.path_join(child), paths)
