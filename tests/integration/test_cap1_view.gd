extends GutTest
## Loading the baked level and building all its chunks.

const LOAD_LIMIT_MS: int = 5000
const VIEW: PackedScene = preload("res://tests/scenes/cap1_view.tscn")


func test_level_loads_and_builds_under_the_limit() -> void:
	var start: int = Time.get_ticks_msec()
	var world: VoxelWorld = VoxelWorld.new()
	assert_eq(world.grid.load_from(BuildCap1.VOXELS_PATH), OK)
	add_child_autofree(world)
	world.build_all()
	var elapsed: int = Time.get_ticks_msec() - start
	gut.p("load and build: %d ms, %d chunks" % [elapsed, world.chunk_count()])
	assert_lt(elapsed, LOAD_LIMIT_MS)


func test_view_scene_marks_the_entities() -> void:
	var view: Node3D = VIEW.instantiate()
	add_child_autofree(view)
	await wait_physics_frames(2)
	assert_gt(view.find_children("*", "Label3D", true, false).size(), 100)
