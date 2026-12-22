extends GutTest

const SAVE_PATH: String = "user://test_grid.voxels"
const CHUNK: int = Cfg.World.CHUNK

var grid: VoxelGrid


func before_each() -> void:
	grid = VoxelGrid.new()


func after_all() -> void:
	DirAccess.remove_absolute(SAVE_PATH)


func test_set_and_get_inside_chunk() -> void:
	grid.set_block(Vector3i(3, 4, 5), Types.BlockId.STONE)
	assert_eq(grid.get_block(Vector3i(3, 4, 5)), Types.BlockId.STONE)
	assert_eq(grid.get_block(Vector3i(3, 4, 6)), Types.BlockId.AIR)


func test_get_set_on_chunk_borders() -> void:
	var cells: Array[Vector3i] = [
		Vector3i(CHUNK - 1, 0, 0),
		Vector3i(CHUNK, 0, 0),
		Vector3i(0, CHUNK - 1, CHUNK),
		Vector3i(CHUNK * 2 - 1, CHUNK * 2 - 1, CHUNK * 3 - 1),
	]
	for i: int in cells.size():
		grid.set_block(cells[i], i + 1)
	for i: int in cells.size():
		assert_eq(grid.get_block(cells[i]), i + 1)


func test_is_solid_outside_world() -> void:
	assert_true(grid.is_solid(Vector3i(-1, 0, 0)))
	assert_true(grid.is_solid(Vector3i(0, -1, 0)))
	assert_true(grid.is_solid(Vector3i(Cfg.World.SIZE_X, 0, 0)))
	assert_true(grid.is_solid(Vector3i(0, Cfg.World.SIZE_Y, 0)))
	assert_true(grid.is_solid(Vector3i(0, 0, Cfg.World.SIZE_Z)))
	assert_false(grid.is_solid(Vector3i(5, 5, 5)))


func test_set_outside_world_is_ignored() -> void:
	grid.set_block(Vector3i(-1, 0, 0), Types.BlockId.STONE)
	assert_eq(grid.chunk_coords().size(), 0)
	assert_eq(grid.get_block(Vector3i(-1, 0, 0)), Types.BlockId.AIR)


func test_set_marks_chunk_dirty() -> void:
	grid.set_block(Vector3i(5, 5, 5), Types.BlockId.DIRT)
	assert_eq(grid.dirty_chunks(), [Vector3i(0, 0, 0)] as Array[Vector3i])
	grid.clear_dirty()
	assert_eq(grid.dirty_chunks().size(), 0)


func test_edge_change_marks_neighbor() -> void:
	grid.set_block(Vector3i(CHUNK - 1, 5, 5), Types.BlockId.DIRT)
	var dirty: Array[Vector3i] = grid.dirty_chunks()
	assert_eq(dirty.size(), 2)
	assert_true(dirty.has(Vector3i(0, 0, 0)))
	assert_true(dirty.has(Vector3i(1, 0, 0)))


func test_corner_change_marks_all_touching_chunks() -> void:
	grid.set_block(Vector3i(CHUNK, CHUNK, CHUNK), Types.BlockId.DIRT)
	assert_eq(grid.dirty_chunks().size(), 8)


func test_world_edge_does_not_mark_missing_chunk() -> void:
	grid.set_block(Vector3i(0, 5, 5), Types.BlockId.DIRT)
	assert_eq(grid.dirty_chunks().size(), 1)


func test_same_value_is_not_dirty() -> void:
	grid.set_block(Vector3i(5, 5, 5), Types.BlockId.DIRT)
	grid.clear_dirty()
	grid.set_block(Vector3i(5, 5, 5), Types.BlockId.DIRT)
	assert_eq(grid.dirty_chunks().size(), 0)


func test_empty_chunk_is_dropped() -> void:
	grid.set_block(Vector3i(5, 5, 5), Types.BlockId.DIRT)
	grid.set_block(Vector3i(5, 5, 5), Types.BlockId.AIR)
	assert_false(grid.has_chunk(Vector3i.ZERO))


func test_fill_box_equals_setting_every_block() -> void:
	var one_by_one: VoxelGrid = VoxelGrid.new()
	var rng: Rng = Rng.new(11)
	for _i: int in 12:
		var from: Vector3i = Vector3i(
			rng.range_int(-3, 40), rng.range_int(-3, 40), rng.range_int(-3, 40)
		)
		var to: Vector3i = (
			from + Vector3i(rng.range_int(0, 20), rng.range_int(0, 20), rng.range_int(0, 20))
		)
		var id: int = rng.range_int(0, Cfg.Blocks.COUNT - 1)
		grid.fill_box(from, to, id)
		for y: int in range(from.y, to.y + 1):
			for z: int in range(from.z, to.z + 1):
				for x: int in range(from.x, to.x + 1):
					one_by_one.set_block(Vector3i(x, y, z), id)
	assert_true(grid.equals(one_by_one))
	for chunk: Vector3i in one_by_one.dirty_chunks():
		assert_true(grid.dirty_chunks().has(chunk), str(chunk))


func test_fill_box_with_air_drops_the_chunk() -> void:
	grid.fill_box(Vector3i.ZERO, Vector3i(3, 3, 3), Types.BlockId.STONE)
	grid.fill_box(Vector3i.ZERO, Vector3i(3, 3, 3), Types.BlockId.AIR)
	assert_false(grid.has_chunk(Vector3i.ZERO))


func test_save_and_load_gives_same_grid() -> void:
	var rng: Rng = Rng.new(7)
	for _i: int in 500:
		var p: Vector3i = Vector3i(
			rng.range_int(0, Cfg.World.SIZE_X - 1),
			rng.range_int(0, Cfg.World.SIZE_Y - 1),
			rng.range_int(0, Cfg.World.SIZE_Z - 1)
		)
		grid.set_block(p, rng.range_int(1, Cfg.Blocks.COUNT - 1))
	assert_eq(grid.save_to(SAVE_PATH), OK)
	var loaded: VoxelGrid = VoxelGrid.new()
	assert_eq(loaded.load_from(SAVE_PATH), OK)
	assert_true(grid.equals(loaded))
	assert_gt(loaded.dirty_chunks().size(), 0)


func test_load_missing_file_fails() -> void:
	assert_ne(grid.load_from("user://does_not_exist.voxels"), OK)
