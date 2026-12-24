extends GutTest


func test_four_voxels_allow_exactly_sixteen_hits() -> void:
	var staff: PlayerStaff = PlayerStaff.new()
	assert_true(staff.arm(4))
	for hit_index: int in 16:
		assert_eq(staff.hit(), hit_index == 15)
		if hit_index < 15:
			staff.step(Cfg.Staff.COOLDOWN)
	assert_false(staff.armed)
	assert_eq(staff.voxels, 0)


func test_air_miss_does_not_wear_staff() -> void:
	var staff: PlayerStaff = PlayerStaff.new()
	staff.arm(4)
	assert_false(staff.register_attack(false))
	assert_eq(staff.voxels, 4)
	assert_eq(staff.hits, 0)


func test_disarm_returns_remaining_voxels() -> void:
	var staff: PlayerStaff = PlayerStaff.new()
	staff.arm(4)
	for _hit_index: int in Cfg.Staff.HITS_PER_VOXEL:
		staff.hit()
		staff.step(Cfg.Staff.COOLDOWN)
	assert_eq(staff.disarm(), 3)
	assert_false(staff.armed)


func test_sweep_covers_from_left_to_right_within_reach() -> void:
	var near: float = Cfg.Staff.REACH - 0.1
	for side: Vector3 in [Vector3.LEFT, Vector3.FORWARD, Vector3.RIGHT]:
		assert_true(PlayerStaff.in_sweep(side * near, Vector3.FORWARD), str(side))
	assert_false(PlayerStaff.in_sweep(Vector3.BACK * near, Vector3.FORWARD))
	assert_false(PlayerStaff.in_sweep(Vector3.LEFT * (Cfg.Staff.REACH + 0.1), Vector3.FORWARD))
