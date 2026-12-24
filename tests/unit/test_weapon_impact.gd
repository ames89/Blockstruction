extends GutTest


func test_a_kill_freezes_longer_than_a_hit() -> void:
	assert_eq(CombatRules.weapon_pause(false), Cfg.Attack.WEAPON_HITSTOP)
	assert_eq(CombatRules.weapon_pause(true), Cfg.Attack.FINISHER_HITSTOP)
	assert_gt(Cfg.Attack.FINISHER_HITSTOP, Cfg.Attack.WEAPON_HITSTOP)
	assert_gt(Cfg.Attack.WEAPON_HITSTOP, Cfg.Attack.HITSTOP)


func test_the_swing_goes_from_left_to_right() -> void:
	assert_almost_eq(PlayerStaff.swing_progress(Vector3(-1, 0, 0)), 0.0, 0.001, "left")
	assert_almost_eq(PlayerStaff.swing_progress(Vector3(0, 0.3, -1)), 0.5, 0.001, "ahead")
	assert_almost_eq(
		PlayerStaff.swing_progress(Vector3(1, 0, 0)), Cfg.Staff.SWING_HOLD_MAX, 0.001, "right"
	)


func test_a_kill_and_high_quality_make_more_sparks() -> void:
	assert_eq(WeaponBurst.spark_count(false, false), Cfg.HitBurst.COUNT_HIGH)
	assert_eq(WeaponBurst.spark_count(true, false), Cfg.HitBurst.COUNT_LOW)
	assert_eq(WeaponBurst.spark_count(false, true), 28)
	assert_eq(WeaponBurst.spark_count(true, true), 18)


func test_sparks_start_at_the_hit_and_fly_out() -> void:
	var velocity: Vector3 = Vector3(8, 0, 0)
	assert_eq(WeaponBurst.spark_offset(velocity, 0.0), Vector3.ZERO)
	var early: Vector3 = WeaponBurst.spark_offset(velocity, 0.05)
	var late: Vector3 = WeaponBurst.spark_offset(velocity, 0.3)
	assert_gt(early.x, 0.2, "already open during the freeze")
	assert_gt(late.x, early.x)
	assert_lt(late.y, early.y, "they fall")
