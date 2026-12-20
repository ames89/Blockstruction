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
