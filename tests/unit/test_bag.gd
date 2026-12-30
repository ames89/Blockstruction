extends GutTest


func test_capacity_shrinks_with_relic() -> void:
	var bag: VoxelBag = VoxelBag.new()
	assert_eq(bag.capacity(Types.VoxelKind.GENERIC), Cfg.Bag.CAPACITY)
	assert_eq(bag.add(Types.VoxelKind.RELIC, 3), 3)
	assert_eq(bag.capacity(Types.VoxelKind.GENERIC), Cfg.Bag.CAPACITY - 3)
	assert_eq(bag.add(Types.VoxelKind.GENERIC, 200), Cfg.Bag.CAPACITY - 3)
	assert_eq(bag.total(), Cfg.Bag.CAPACITY - 3)


func test_each_material_has_its_own_limit() -> void:
	var bag: VoxelBag = VoxelBag.new()
	assert_eq(bag.add(Types.VoxelKind.GENERIC, 99), 99)
	assert_eq(bag.add(Types.VoxelKind.CRYSTAL, 100), 100)
	assert_eq(bag.add(Types.VoxelKind.CRYSTAL, 1), 0)
	assert_eq(bag.total(), 199)


func test_crystal_does_not_take_generic_room() -> void:
	var bag: VoxelBag = VoxelBag.new()
	bag.add(Types.VoxelKind.CRYSTAL, 100)
	assert_eq(bag.add(Types.VoxelKind.GENERIC, 200), 99)


func test_crystal_is_lost_after_generic() -> void:
	var bag: VoxelBag = VoxelBag.new()
	bag.add(Types.VoxelKind.GENERIC, 5)
	bag.add(Types.VoxelKind.CRYSTAL, 10)
	bag.remove(3)
	assert_eq([bag.generic, bag.crystal], [2, 10])
	bag.remove(4)
	assert_eq([bag.generic, bag.crystal], [0, 8])


func test_remove_follows_lose_order_and_keeps_relic() -> void:
	var bag: VoxelBag = VoxelBag.new()
	bag.add(Types.VoxelKind.RELIC, 2)
	bag.add(Types.VoxelKind.GENERIC, 2)
	bag.add(Types.VoxelKind.CRYSTAL, 3)
	bag.add(Types.VoxelKind.BRISA, 4)

	var lost: Dictionary = bag.remove(6)
	var lost_generic: int = lost[Types.VoxelKind.GENERIC]
	var lost_crystal: int = lost[Types.VoxelKind.CRYSTAL]
	var lost_brisa: int = lost[Types.VoxelKind.BRISA]
	assert_eq(lost_generic, 2)
	assert_eq(lost_crystal, 3)
	assert_eq(lost_brisa, 1)
	assert_eq(bag.relic, 2)
	assert_eq(bag.brisa, 3)

	var rest: Dictionary = bag.remove(99)
	var rest_brisa: int = rest[Types.VoxelKind.BRISA]
	assert_eq(rest_brisa, 3)
	assert_eq(bag.total(), 0)
	assert_eq(bag.relic, 2)


func test_spend() -> void:
	var bag: VoxelBag = VoxelBag.new()
	bag.add(Types.VoxelKind.GENERIC, 5)
	bag.add(Types.VoxelKind.RELIC, 1)
	assert_false(bag.spend(6, Types.VoxelKind.GENERIC))
	assert_false(bag.spend(1, Types.VoxelKind.RELIC))
	assert_true(bag.spend(4, Types.VoxelKind.GENERIC))
	assert_eq(bag.generic, 1)


func test_respawn_bag_uses_max_of_snapshot_and_min() -> void:
	var low_snap: Dictionary = {"generic": 3, "crystal": 1, "brisa": 0, "relic": 1}
	var restored_low: VoxelBag = Game.compute_respawn_bag(low_snap, 10)
	assert_eq(restored_low.total(), 10)
	assert_eq(restored_low.relic, 1)

	var high_snap: Dictionary = {"generic": 15, "crystal": 2, "brisa": 0, "relic": 0}
	var restored_high: VoxelBag = Game.compute_respawn_bag(high_snap, 10)
	assert_eq(restored_high.total(), 17)


func test_relic_pushes_out_generic_then_brisa_never_crystal() -> void:
	var bag: VoxelBag = VoxelBag.new()
	bag.add(Types.VoxelKind.GENERIC, 99)
	bag.add(Types.VoxelKind.CRYSTAL, 50)
	assert_eq(bag.add(Types.VoxelKind.RELIC, 12), 12)
	assert_eq([bag.generic, bag.crystal], [87, 50])

	bag.reset()
	bag.add(Types.VoxelKind.GENERIC, 5)
	bag.add(Types.VoxelKind.BRISA, 94)
	bag.add(Types.VoxelKind.RELIC, 12)
	assert_eq([bag.generic, bag.brisa], [0, 87])
