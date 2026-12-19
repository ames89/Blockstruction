extends GutTest

const CHUNK: int = Cfg.World.CHUNK

var grid: VoxelGrid


func before_each() -> void:
	grid = VoxelGrid.new()


func test_empty_chunk_has_no_boxes() -> void:
	assert_eq(ChunkCollider.build(grid, Vector3i.ZERO).size(), 0)


func test_full_chunk_is_one_box() -> void:
	grid.fill_box(Vector3i.ZERO, Vector3i(CHUNK - 1, CHUNK - 1, CHUNK - 1), Types.BlockId.STONE)
	var boxes: Array[AABB] = ChunkCollider.build(grid, Vector3i.ZERO)
	assert_eq(boxes.size(), 1)
	var expected: AABB = AABB(Vector3.ZERO, Vector3(CHUNK, CHUNK, CHUNK))
	assert_true(boxes[0].is_equal_approx(expected))


func test_checkerboard_has_one_box_per_block() -> void:
	var count: int = 0
	for y: int in CHUNK:
		for z: int in CHUNK:
			for x: int in CHUNK:
				if (x + y + z) % 2 == 0:
					grid.set_block(Vector3i(x, y, z), Types.BlockId.STONE)
					count += 1
	assert_eq(ChunkCollider.build(grid, Vector3i.ZERO).size(), count)


func test_boxes_cover_exactly_the_solid_blocks() -> void:
	var rng: Rng = Rng.new(3)
	for _i: int in 600:
		var p: Vector3i = Vector3i(
			rng.range_int(0, CHUNK - 1), rng.range_int(0, CHUNK - 1), rng.range_int(0, CHUNK - 1)
		)
		grid.set_block(p, Types.BlockId.STONE)
	var covered: Dictionary[Vector3i, int] = {}
	for box: AABB in ChunkCollider.build(grid, Vector3i.ZERO):
		for y: int in int(box.size.y):
			for z: int in int(box.size.z):
				for x: int in int(box.size.x):
					var p: Vector3i = Vector3i(box.position) + Vector3i(x, y, z)
					covered[p] = covered.get(p, 0) + 1
	for y: int in CHUNK:
		for z: int in CHUNK:
			for x: int in CHUNK:
				var p: Vector3i = Vector3i(x, y, z)
				var times: int = covered.get(p, 0)
				assert_eq(times, 1 if grid.is_solid(p) else 0, str(p))


func test_flat_floor_is_one_box() -> void:
	grid.fill_box(Vector3i(0, 0, 0), Vector3i(CHUNK - 1, 3, CHUNK - 1), Types.BlockId.DIRT)
	assert_eq(ChunkCollider.build(grid, Vector3i.ZERO).size(), 1)
