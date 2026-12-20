extends GutTest


func test_pound_layer_has_nine_cells_in_one_y_layer() -> void:
	var center: Vector3i = Vector3i(8, 12, 5)
	var cells: Array[Vector3i] = VoxelMining.pound_layer(center)
	assert_eq(cells.size(), 9)
	assert_true(cells.has(center))
	for cell: Vector3i in cells:
		assert_eq(cell.y, center.y)
		assert_lte(absi(cell.x - center.x), 1)
		assert_lte(absi(cell.z - center.z), 1)


func test_seeded_grass_layer_drops_exactly_nine_generic_voxels() -> void:
	var rng: Rng = Rng.new(Cfg.World.SEED + Cfg.Bag.SEED_OFFSET)
	var dropped: int = 0
	for _cell: Vector3i in VoxelMining.pound_layer(Vector3i.ZERO):
		dropped += VoxelMining.drop_count(Types.BlockId.GRASS, rng)
	assert_eq(dropped, 12)


func test_pound_on_grass_breaks_all_nine_blocks() -> void:
	var grid: VoxelGrid = VoxelGrid.new()
	var damage: BlockDamage = BlockDamage.new(grid)
	var broken: int = 0
	for cell: Vector3i in VoxelMining.pound_layer(Vector3i(8, 4, 8)):
		grid.set_block(cell, Types.BlockId.GRASS)
		if damage.hit(cell, BlockDamage.Tool.POUND, 0.0) == BlockDamage.Result.BROKEN:
			broken += 1
	assert_eq(broken, 9)


func test_each_crack_face_shows_the_whole_tile() -> void:
	var arrays: Array = ChunkMesher.crack_cube_arrays(1.0)
	var uvs: PackedVector2Array = arrays[Mesh.ARRAY_TEX_UV]
	assert_eq(uvs.size(), 24)
	for face: int in 6:
		var area: Rect2 = Rect2(uvs[face * 4], Vector2.ZERO)
		for corner: int in 4:
			area = area.expand(uvs[face * 4 + corner])
		assert_eq(area, Rect2(0.0, 0.0, 1.0, 1.0))
