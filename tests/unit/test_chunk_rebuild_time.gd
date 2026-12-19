extends GutTest
## Meshing plus collision of one half-full chunk must stay under the budget.

const CHUNK: int = Cfg.World.CHUNK


func _rebuild_ms(grid: VoxelGrid, chunk: Vector3i = Vector3i.ZERO) -> float:
	var start: int = Time.get_ticks_usec()
	ChunkMesher.build(grid, chunk)
	ChunkCollider.build(grid, chunk)
	return float(Time.get_ticks_usec() - start) / 1000.0


func test_half_full_terrain_chunk_under_budget() -> void:
	var grid: VoxelGrid = VoxelGrid.new()
	var rng: Rng = Rng.new(5)
	# Terrain over 3x3 chunks, half the height of a chunk, with a bumpy surface.
	# The chunk measured is the middle one, so its sides touch more terrain.
	for z: int in range(0, CHUNK * 3):
		for x: int in range(0, CHUNK * 3):
			var height: int = CHUNK / 2 + rng.range_int(-1, 1)
			for y: int in height:
				grid.set_block(Vector3i(x, y, z), Types.BlockId.STONE)
	var middle: Vector3i = Vector3i(1, 0, 1)
	_rebuild_ms(grid, middle)  # warm up
	var best: float = INF
	for _i: int in 5:
		best = minf(best, _rebuild_ms(grid, middle))
	gut.p("half-full terrain chunk: %.2f ms" % best)
	assert_lt(best, Cfg.Streaming.BUILD_BUDGET_MS)


func test_worst_case_scattered_chunk_time_is_reported() -> void:
	var grid: VoxelGrid = VoxelGrid.new()
	var rng: Rng = Rng.new(5)
	for y: int in CHUNK:
		for z: int in CHUNK:
			for x: int in CHUNK:
				if rng.next_float() < 0.5:
					grid.set_block(Vector3i(x, y, z), Types.BlockId.STONE)
	var ms: float = _rebuild_ms(grid)
	gut.p("50%% scattered chunk (worst case): %.2f ms" % ms)
	assert_gt(ms, 0.0)
