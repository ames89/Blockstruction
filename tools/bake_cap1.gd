extends SceneTree
## Builds chapter 1 and saves levels/cap1/cap1.voxels. Run it again after any
## change to levels/cap1/build_cap1.gd and commit the result.
## Run: godot --headless --script tools/bake_cap1.gd


func _initialize() -> void:
	var start: int = Time.get_ticks_msec()
	var grid: VoxelGrid = VoxelGrid.new()
	BuildCap1.new().build(grid, Rng.new(Cfg.World.SEED))
	var path: String = ProjectSettings.globalize_path(BuildCap1.VOXELS_PATH)
	var error: Error = grid.save_to(path)
	if error != OK:
		push_error("Could not save %s (%s)" % [path, error_string(error)])
	print("Horneado en %d ms: %s" % [Time.get_ticks_msec() - start, path])
	quit(0 if error == OK else 1)
