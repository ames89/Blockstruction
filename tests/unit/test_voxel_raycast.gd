extends GutTest

var grid: VoxelGrid


func before_each() -> void:
	grid = VoxelGrid.new()
	grid.set_block(Vector3i(10, 10, 10), Types.BlockId.STONE)


func _center(p: Vector3i) -> Vector3:
	return Vector3(p) + Vector3(0.5, 0.5, 0.5)


func test_hits_along_each_axis() -> void:
	var target: Vector3i = Vector3i(10, 10, 10)
	var dirs: Array[Vector3i] = [
		Vector3i(1, 0, 0),
		Vector3i(-1, 0, 0),
		Vector3i(0, 1, 0),
		Vector3i(0, -1, 0),
		Vector3i(0, 0, 1),
		Vector3i(0, 0, -1),
	]
	for dir: Vector3i in dirs:
		# Start 5 blocks away on the side opposite to `dir`, aimed at the block.
		var origin: Vector3 = _center(target) - Vector3(dir) * 5.0
		var hit: Dictionary = VoxelRaycast.cast(grid, origin, Vector3(dir), 20.0)
		assert_false(hit.is_empty(), "no hit for %s" % dir)
		var pos: Vector3i = hit["pos"]
		var normal: Vector3i = hit["normal"]
		var dist: float = hit["dist"]
		var block: int = hit["block"]
		assert_eq(pos, target)
		assert_eq(normal, -dir, "normal for %s" % dir)
		assert_almost_eq(dist, 4.5, 0.001)
		assert_eq(block, Types.BlockId.STONE)


func test_diagonal_hit() -> void:
	var origin: Vector3 = _center(Vector3i(10, 10, 10)) + Vector3(-4, -4, -4)
	var hit: Dictionary = VoxelRaycast.cast(grid, origin, Vector3(1, 1, 1), 20.0)
	assert_false(hit.is_empty())
	var pos: Vector3i = hit["pos"]
	var normal: Vector3i = hit["normal"]
	assert_eq(pos, Vector3i(10, 10, 10))
	assert_eq(absi(normal.x) + absi(normal.y) + absi(normal.z), 1)


func test_miss_beyond_max_dist() -> void:
	var origin: Vector3 = _center(Vector3i(10, 10, 10)) - Vector3(5, 0, 0)
	assert_true(VoxelRaycast.cast(grid, origin, Vector3.RIGHT, 3.0).is_empty())


func test_miss_when_aiming_away() -> void:
	var origin: Vector3 = _center(Vector3i(10, 10, 10)) - Vector3(5, 0, 0)
	assert_true(VoxelRaycast.cast(grid, origin, Vector3.LEFT, 20.0).is_empty())


func test_returns_nearest_block() -> void:
	grid.set_block(Vector3i(12, 10, 10), Types.BlockId.DIRT)
	var origin: Vector3 = _center(Vector3i(10, 10, 10)) + Vector3(5, 0, 0)
	var hit: Dictionary = VoxelRaycast.cast(grid, origin, Vector3.LEFT, 20.0)
	var pos: Vector3i = hit["pos"]
	var normal: Vector3i = hit["normal"]
	assert_eq(pos, Vector3i(12, 10, 10))
	assert_eq(normal, Vector3i(1, 0, 0))


func test_start_inside_block_has_zero_normal() -> void:
	var hit: Dictionary = VoxelRaycast.cast(grid, _center(Vector3i(10, 10, 10)), Vector3.UP, 5.0)
	var pos: Vector3i = hit["pos"]
	var normal: Vector3i = hit["normal"]
	assert_eq(pos, Vector3i(10, 10, 10))
	assert_eq(normal, Vector3i.ZERO)


func test_zero_direction_is_a_miss() -> void:
	assert_true(VoxelRaycast.cast(grid, Vector3.ZERO, Vector3.ZERO, 5.0).is_empty())


func test_ray_starting_outside_world_enters_it() -> void:
	var origin: Vector3 = Vector3(-5.0, 10.5, 10.5)
	var hit: Dictionary = VoxelRaycast.cast(grid, origin, Vector3.RIGHT, 30.0)
	var pos: Vector3i = hit["pos"]
	assert_eq(pos, Vector3i(10, 10, 10))
