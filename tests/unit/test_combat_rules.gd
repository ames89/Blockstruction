extends GutTest


func after_each() -> void:
	Game.reset()


func test_staff_kill_pays_one_and_a_half_times_rounded_up() -> void:
	assert_eq(CombatRules.loot_count(Cfg.Enemies.SOLDIER_LOOT, 0, "staff"), 8)


func test_dash_kill_pays_the_base_loot() -> void:
	assert_eq(CombatRules.loot_count(Cfg.Enemies.SOLDIER_LOOT, 0, "dash"), 5)
	assert_eq(CombatRules.loot_count(Cfg.Enemies.SOLDIER_LOOT, 0, "pound"), 5)
	assert_eq(CombatRules.loot_count(Cfg.Enemies.SOLDIER_LOOT, 0, "stomp"), 5)


func test_thief_drops_what_it_stole_on_top() -> void:
	assert_eq(CombatRules.loot_count(Cfg.Enemies.THIEF_LOOT, 5, "dash"), 9)
	assert_eq(CombatRules.loot_count(Cfg.Enemies.THIEF_LOOT, 5, "staff"), 6 + 5)


func test_damage_by_source() -> void:
	assert_eq(CombatRules.damage_of("dash"), 1)
	assert_eq(CombatRules.damage_of("stomp"), 1)
	assert_eq(CombatRules.damage_of("pound"), 2)
	assert_eq(CombatRules.damage_of("staff"), 1)


func test_stomp_needs_a_fast_fall_from_above() -> void:
	var enemy: Vector3 = Vector3(0, 0, 0)
	assert_true(CombatRules.stomp_lands(Vector3(0, 1.2, 0), 5.0, enemy))
	assert_false(CombatRules.stomp_lands(Vector3(0, 1.2, 0), 3.0, enemy), "too slow")
	assert_false(CombatRules.stomp_lands(Vector3(0, -1.2, 0), 8.0, enemy), "from below")


func test_pound_reaches_two_meters() -> void:
	assert_true(CombatRules.pound_lands(Vector3.ZERO, Vector3(1.9, 0.5, 0)))
	assert_false(CombatRules.pound_lands(Vector3.ZERO, Vector3(2.2, 0.5, 0)))


func test_noise_radius_grows_with_noise() -> void:
	assert_false(CombatRules.hears(Vector3(12, 0, 0), Vector3.ZERO, 0.0))
	assert_false(CombatRules.hears(Vector3(12, 0, 0), Vector3.ZERO, 1.0))  # 8 + 2
	assert_true(CombatRules.hears(Vector3(12, 0, 0), Vector3.ZERO, 3.0))  # 8 + 6


func test_loot_disappears_after_three_seconds() -> void:
	var pickups: PickupSystem = PickupSystem.new()
	add_child_autofree(pickups)
	pickups.scatter(Vector3.ZERO, {Types.VoxelKind.GENERIC: 8}, Cfg.Bag.LOOT_LIFETIME)
	assert_eq(pickups.count(), 8)
	var far: Vector3 = Vector3(100, 100, 100)
	for _i: int in 170:  # 2.83 s
		pickups.step(1.0 / 60.0, far)
	assert_eq(pickups.count(), 8)
	for _i: int in 20:
		pickups.step(1.0 / 60.0, far)
	assert_eq(pickups.count(), 0)
