extends GutTest
## The chapter 1 grid: deterministic, baked file up to date, key places open.

const PATH_A: String = "user://test_cap1_a.voxels"
const PATH_B: String = "user://test_cap1_b.voxels"
const BAKE_LIMIT_MS: int = 20000

const TREES_CUT_BY_PIT_PATH: int = 2  ## forest trees where the detour goes now

var grid: VoxelGrid
var build_ms: int = 0


func before_all() -> void:
	var start: int = Time.get_ticks_msec()
	grid = _build()
	build_ms = Time.get_ticks_msec() - start


func after_all() -> void:
	DirAccess.remove_absolute(PATH_A)
	DirAccess.remove_absolute(PATH_B)


func _build() -> VoxelGrid:
	var built: VoxelGrid = VoxelGrid.new()
	BuildCap1.new().build(built, Rng.new(Cfg.World.SEED))
	return built


func test_baking_twice_gives_the_same_file() -> void:
	assert_eq(grid.save_to(PATH_A), OK)
	assert_eq(_build().save_to(PATH_B), OK)
	assert_eq(FileAccess.get_sha256(PATH_A), FileAccess.get_sha256(PATH_B))


func test_committed_file_matches_the_builder() -> void:
	assert_true(grid.equals(BuildCap1.load_baked()), "corre tools/bake_cap1.gd")


func test_building_is_fast_enough() -> void:
	gut.p("build: %d ms" % build_ms)
	assert_lt(build_ms, BAKE_LIMIT_MS)


func test_ground_heights_of_every_zone() -> void:
	assert_eq(grid.ground_at(28, 62), 13, "crater")
	assert_eq(grid.ground_at(5, 5), 20, "rim")
	assert_eq(grid.ground_at(53, 64), 14, "ditch")
	assert_eq(grid.ground_at(62, 10), 30, "barrier")
	assert_eq(grid.ground_at(75, 64), 20, "forest path")
	assert_eq(grid.ground_at(200, 95), 12, "practice crater")
	assert_eq(grid.ground_at(220, 20), 3, "abyss")
	assert_eq(grid.ground_at(250, 100), 26, "mesa")


func test_forest_has_every_tree() -> void:
	var trunks: int = 0
	for z: int in range(1, Cfg.World.SIZE_Z - 1):
		for x: int in range(BuildCap1.Z1_FIRST_X, BuildCap1.Z1_LAST_X + 1):
			for y: int in range(18, 23):
				if (
					grid.get_block(Vector3i(x, y, z)) == Types.BlockId.WOOD
					and grid.get_block(Vector3i(x, y - 1, z)) != Types.BlockId.WOOD
				):
					trunks += 1
	var expected: int = BuildCap1.TREE_COUNT + BuildCap1.SOUTH_TREES + 8 - TREES_CUT_BY_PIT_PATH
	assert_eq(trunks, expected, "forest, south strip and the two 2x2 twin trunks")


func test_forest_paths_are_flat_and_open() -> void:
	for path: Array[Vector2] in [BuildCap1.PATH_MAIN, BuildCap1.PATH_NORTH, BuildCap1.PATH_SOUTH]:
		for i: int in path.size() - 1:
			for step: int in 20:
				var at: Vector2 = path[i].lerp(path[i + 1], step / 20.0)
				if Rect2(83, 31, 10, 10).has_point(at):
					continue  # the door of Puesto 7
				assert_eq(grid.ground_at(floori(at.x), floori(at.y)), 20, str(at))


func test_arena_ring_is_one_layer_over_the_void() -> void:
	var ring: Vector3i = Vector3i(276 + 11, 25, 64)
	assert_eq(grid.get_block(ring), Types.BlockId.SAND)
	assert_false(grid.is_solid(ring + Vector3i.DOWN))
	assert_true(grid.is_solid(Vector3i(276, 10, 64)), "the disc reaches the floor")
