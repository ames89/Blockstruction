extends GutTest


func test_four_voxels_allow_exactly_eight_hits() -> void:
	var staff: PlayerStaff = PlayerStaff.new()
	assert_true(staff.arm(4))
	for hit_index: int in 8:
		assert_eq(staff.hit(), hit_index == 7)
		if hit_index < 7:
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
	for _hit_index: int in 2:
		staff.hit()
		staff.step(Cfg.Staff.COOLDOWN)
	assert_eq(staff.disarm(), 3)
	assert_false(staff.armed)
